# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A held note that's exact: its harmonics, its breath, its pitch, and its players.
class HornTest < Minitest::Test
  TURN = 2 * Math::PI
  RATE = 8000
  HORN = Foley::Horn.new(pitch: 200.0, harmonics: [1.0, 0.8, 0.5, 0.3], breath: 1.0, attack: 0.0, release: 0.0, length: 0.1, human: 0)
  SAWTOOTH = Array.new(100) { 1.0 / (it + 1) }

  def test_at_a_breath_of_1_each_harmonic_is_as_loud_as_the_list_says
    expected = [0, 7, 799].map { |index| [1.0, 0.8, 0.5, 0.3].each.with_index(1).sum { |loudness, number| loudness * Math.sin(number * TURN * 200.0 * index / RATE) } }

    assert_all_close expected, levels(HORN).values_at(0, 7, 799)
  end

  def test_each_octave_up_loses_the_breath_once_more = assert_all_close [0.5, 0.8 * 0.25, 0.5 * (0.5 ** (1 + Math.log2(3))), 0.3 * 0.125], [1, 2, 3, 4].map { loudness(HORN.with(breath: 0.5), 200.0 * it) }

  def test_at_a_breath_of_0_its_silent = assert_equal [0.0], levels(HORN.with(breath: 0.0)).uniq

  def test_a_breath_below_0_is_0_and_above_1_is_1 = assert_equal [levels(HORN.with(breath: 0.0)), levels(HORN)], [levels(HORN.with(breath: -0.3)), levels(HORN.with(breath: 1.2))]

  def test_the_breath_can_move
    swelling = levels(HORN.with(harmonics: [0.0, 1.0], breath: Knob.new { it * 10 }))
    index = 407

    assert_in_delta (0.509 ** 2) * Math.sin(2 * TURN * 200.0 * index / RATE), swelling.fetch(index), 1e-4
  end

  def test_the_pitch_can_move_without_a_jump_in_the_wave
    rising = levels(HORN.with(harmonics: [1.0], pitch: Knob.new { 200.0 + (1000.0 * it) }))
    angles = [100, 500, 799].map { TURN * ((200.0 * it / RATE) + (500.0 * ((it.fdiv(RATE) ** 2) - (it.fdiv(RATE) / RATE)))) }

    assert_all_close angles.map { Math.sin(it) }, rising.values_at(100, 500, 799)
  end

  def test_it_asks_for_each_time_once_however_many_play_and_none_long_past_the_end
    knobs = Array.new(2) { Knob.new { 0.5 } }
    pitch, breath = knobs
    levels(HORN.with(pitch:, breath:, players: 3))

    knobs.each { assert_equal (0..21).map { |count| count.fdiv(200) }, it.asked }
  end

  def test_a_harmonic_at_half_the_rate_or_above_is_left_out
    [RATE / 4.0, 3000.0].each { assert_equal levels(HORN.with(pitch: it, harmonics: [1.0])), levels(HORN.with(pitch: it)) }
    refute_equal levels(HORN.with(pitch: 1999.0, harmonics: [1.0])), levels(HORN.with(pitch: 1999.0))
  end

  def test_a_pitch_of_0_is_silent = assert_equal [0.0], levels(HORN.with(pitch: 0)).uniq

  def test_a_pitch_below_0_is_the_same_wave_backward = assert_all_close levels(HORN.with(pitch: 3000.0)).map(&:-@), levels(HORN.with(pitch: -3000.0))

  # The second harmonic is under half the rate until the pitch jumps at 0.05
  # seconds. Foley moves the pitch there from its last answer, at 0.045, so the
  # harmonic is gone by then.
  def test_a_harmonic_that_gets_too_high_fades_before_it_is
    jumping = HORN.with(pitch: Knob.new { (it < 0.0499) ? 1500.0 : 2500.0 })
    second = levels(jumping.with(harmonics: [0.0, 1.0]))
    peaks = second.each_slice(8).map { |slice| slice.map(&:abs).max }

    assert_in_delta 1.0, peaks.first(40).min, 0.01
    assert_equal peaks[40, 5], peaks[40, 5].sort.reverse
    assert_equal [0.0], second.drop(360).uniq
  end

  def test_a_harmonic_that_was_too_high_fades_in_once_it_isnt
    falling = HORN.with(pitch: Knob.new { (it < 0.0499) ? 2500.0 : 1500.0 }, harmonics: [0.0, 1.0])
    second = levels(falling)

    assert_equal [0.0], second.first(400).uniq
    assert_operator second[400, 8].map(&:abs).max, :<, 0.3
    assert_in_delta 1.0, second[440, 8].map(&:abs).max, 0.01
  end

  # A wave above half the rate would fold back to as far below it.
  def test_a_sawtooth_has_no_false_notes
    saw = HORN.with(pitch: 370.0, harmonics: SAWTOOTH)

    assert_all_close [1.0, 0.1, 0.0, 0.0, 0.0], [370.0, 3700.0, 8000 - (370.0 * 11), 8000 - (370.0 * 12), (370.0 * 22) - 8000].map { loudness(saw, it) }
  end

  def test_it_rises_over_its_attack_and_falls_over_its_release
    shaped = levels(HORN.with(attack: 0.02, release: 0.04)).each_with_index.select { |_, index| [80, 400, 641].include?(index) }.map(&:first)

    assert_all_close levels(HORN).values_at(80, 400, 641).zip([0.5, 1.0, (0.1 - (641.0 / RATE)) / 0.04]).map { |level, share| level * share }, shaped
  end

  def test_one_player_is_in_tune_whatever_the_seed_and_the_cents = assert_equal 1, [1, 2].product([0.0, 50.0]).map { |seed, cents| levels(HORN.with(cents:), seed:) }.uniq.size

  def test_the_seed_and_the_variation_choose_the_players
    section = HORN.with(players: 3)

    assert_equal levels(section), levels(section)
    assert_equal 3, [levels(section), levels(section, seed: 2), levels(section.varied(1))].uniq.size
  end

  # A sine for each player, tuned apart enough to tell one from another.
  def test_each_player_has_a_place_within_the_cents_that_no_other_has
    section = HORN.with(pitch: 1000.0, harmonics: [1.0], players: 4, cents: 400.0, length: 0.25)
    clip = Foley::Clip.record(section, take(1))

    4.times { |slice| assert_operator 0.3, :<, strongest(clip, (-200.0 + (100 * slice))..(-100.0 + (100 * slice))) }
    assert_operator 0.05, :>, strongest(clip, 260.0..400.0)
  end

  def test_a_section_is_about_as_loud_as_one_player_from_its_start
    powers = (1..40).map { |seed| levels(HORN.with(players: 8), seed:).sum { it * it } }

    assert_in_delta 1.0, powers.sum / 40 / levels(HORN).sum { it * it }, 0.3
  end

  def test_players_that_no_section_can_have_are_an_error = [0, -1, 2.5, nil].each { |players| assert_equal "players is a whole number, 1 or more, and not #{players.inspect}", assert_raises(ArgumentError) { HORN.with(players:) }.message }

  private def assert_all_close(expected, actual) = expected.zip(actual) { |wanted, level| assert_in_delta wanted, level, 1e-9 }

  private def take(seed) = Foley::Take.new(rate: RATE, seed:)

  private def levels(sound, seed: 1) = Foley::Clip.record(sound, take(seed)).levels

  # How loud the sine at +hertz+ is in +levels+, which hold whole turns of it.
  private def loudness(sound, hertz) = share(levels(sound), hertz)

  private def share(levels, hertz) = 2 * Complex.polar(1.0, -TURN * hertz / RATE).then { |turn| levels.each_with_index.sum { |level, index| level * (turn ** index) } }.abs / levels.size

  private def strongest(clip, cents) = cents.step(4).map { share(clip.levels, 1000.0 * (2 ** (it / 1200.0))) }.max
end
