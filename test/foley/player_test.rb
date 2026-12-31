# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A held note as someone plays it: how it starts and stops, how it wanders, how it
# shakes, and how the players of a section differ.
class PlayerTest < Minitest::Test
  Chance = Foley.const_get(:Chance)
  Scoop = Foley.const_get(:Scoop)
  Section = Foley.const_get(:Section)
  Shaking = Foley.const_get(:Shaking)
  Stirring = Foley.const_get(:Stirring)
  Unsteadiness = Foley.const_get(:Unsteadiness)
  Wander = Foley.const_get(:Wander)

  TURN = 2 * Math::PI
  RATE = 8000
  # The first harmonic and the eighth, at 200 and 1600 hertz.
  HORN = Foley::Horn.new(pitch: 200.0, harmonics: [1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0], breath: 1.0, attack: 0.05, release: 0.1, length: 0.2)
  # Nothing but the breath, since a wave of 0 hertz stays at 0.
  BREATH = HORN.with(pitch: 0.0, attack: 0.0, release: 0.0, length: 0.5)
  SHAKE = Foley::Shake.new(width: 20.0, speed: 5.0, after: 0.5)
  # Each hundredth of a second for 100 seconds.
  TIMES = Array.new(10_000) { it / 100.0 }

  def test_someone_plays_it_and_doesnt_shake_unless_you_say_otherwise = assert_equal [1.0, Foley::Shake.new(width: 0.0)], [HORN.human, HORN.shake]

  def test_a_human_note_isnt_the_exact_one = refute_equal levels(HORN.with(human: 0)), levels(HORN)

  def test_the_high_harmonics_come_in_after_the_low_ones = assert_operator brightness(HORN, 0.01), :<, 0.5 * brightness(HORN, 0.09)

  def test_they_come_in_after_them_even_without_an_attack = assert_operator brightness(HORN.with(attack: 0.0), 0.0), :<, 0.2 * brightness(HORN, 0.09)

  def test_the_high_harmonics_die_before_the_low_ones = assert_operator brightness(HORN, 0.15), :<, 0.5 * brightness(HORN, 0.09)

  def test_they_come_in_and_die_together_in_an_exact_note = [0.01, 0.15].each { assert_in_delta 1.0, brightness(HORN.with(human: 0), it), 0.02 }

  def test_it_doesnt_end_along_a_straight_line
    halfway = 0.145
    exact, human = [0, 1].map { average(HORN.with(human: it, harmonics: [1.0]), 200.0, halfway) }

    assert_in_delta exact ** 2, human, 0.06
  end

  def test_a_human_note_without_a_release_stops_at_once
    ending = levels(BREATH.with(pitch: 200.0)).last(40)

    assert_operator 0.5, :<, ending.map(&:abs).max
  end

  def test_theres_breath_in_it_most_of_all_at_the_start
    noise = levels(BREATH)
    start, held = [noise.first(80), noise.last(2000)].map { power(it) }

    assert_operator start, :>, 25 * held
    assert_operator held, :>, 0.0
  end

  def test_theres_less_breath_in_a_quieter_note_and_none_in_a_silent_or_exact_one
    loud, quiet, silent, exact = [BREATH, BREATH.with(breath: 0.5), BREATH.with(breath: 0.0), BREATH.with(human: 0)].map { power(levels(it)) }

    assert_operator quiet, :<, 0.25 * loud
    assert_equal [0.0, 0.0], [silent, exact]
  end

  def test_it_finds_its_pitch_from_below
    flat, there, sharp, settled = [0.0, 0.075, 0.1, 0.4].map { Scoop.new(20.0).cents(it) }

    assert_equal(-20.0, flat)
    assert_in_delta 0.0, there, 1e-9
    assert_operator sharp, :>, 1.0
    assert_in_delta 0.0, settled, 0.01
  end

  def test_the_start_of_a_note_is_flat = assert_operator lag(HORN.with(harmonics: [1.0], attack: 0.0)), :<, lag(HORN.with(harmonics: [1.0], attack: 0.0, human: 0)) - 0.02

  def test_a_wander_strays_as_far_as_it_says_and_never_much_further
    wander = chance(1).wander(2.0)
    places = TIMES.map { wander.at(it) }

    assert_in_delta 0.0, places.sum / places.size, 0.1
    assert_in_delta 2.0, Math.sqrt(power(places)), 0.1
    assert_operator places.map(&:abs).max, :<=, 2.0 * Math.sqrt(2 * Wander::COUNT)
  end

  def test_the_pitch_the_loudness_and_the_brightness_wander_apart
    unsteady = Unsteadiness.new(chance(2))
    wanders = %i[cents loudness tilt].map { |name| centered(TIMES.map { unsteady.public_send(name, it) }) }

    [6.0, 0.5, 0.5].zip(wanders) { |spread, wander| assert_in_delta spread, Math.sqrt(power(wander)), 0.1 * spread }
    wanders.combination(2) { |one, other| assert_in_delta 0.0, likeness(one, other), 0.2 }
  end

  def test_each_harmonic_moves_by_itself_and_the_higher_ones_further
    stirring = Stirring.new(chance(10))
    moves = [1, 4, 16].map { |number| TIMES.map { 20 * Math.log10(stirring.share(number, it)) } }

    [0.25, 0.5, 1.0].zip(moves) { |spread, move| assert_in_delta spread, Math.sqrt(power(move)), 0.1 * spread }
    moves.combination(2) { |one, other| assert_in_delta 0.0, likeness(one, other), 0.2 }
  end

  def test_no_harmonic_moves_further_than_the_highest_that_anyone_measured = assert_equal [Stirring.spread(24)], [25, 1000].map { Stirring.spread(it) }.uniq

  def test_the_balance_of_a_human_notes_harmonics_moves_and_an_exact_ones_doesnt
    human, exact = [1, 0].map { |human| [0.06, 0.08, 0.09].map { |time| brightness_of(levels(HORN.with(human:, attack: 0.0)), time) }.uniq { it.round(6) } }

    assert_equal [3, 1], [human.size, exact.size]
  end

  def test_an_exact_player_leaves_nothing_to_chance
    exact = chance(3, human: 0.0)

    assert_equal [0.0, 0.0, 7.0], [exact.lean(5.0), exact.wander(5.0).at(0.3), exact.near(7.0, 0.5)]
  end

  def test_an_exact_shake_is_a_sine_that_starts_when_its_told_to
    shaking = Shaking.of(SHAKE, chance(4, human: 0.0))

    [0.0, 0.0, 0.0, 20.0 / 6, -20.0, 20.0].zip([0.0, 0.3, 0.5, 0.55, 1.05, 1.15]) { |cents, time| assert_in_delta cents, shaking.cents(time), 1e-9 }
    assert_equal 0.0, shaking.push(1.05).abs
  end

  def test_no_two_turns_of_a_human_shake_are_alike
    shaking = Shaking.of(SHAKE, chance(5))
    turns = turns_of(TIMES.drop(100).map { shaking.cents(it) })

    assert_in_delta 0.1, unevenness(turns.map(&:size)), 0.04
    assert_in_delta 0.25, unevenness(turns.map(&:max)), 0.08
  end

  def test_the_loudness_goes_with_the_shake_though_not_exactly
    shaking = Shaking.of(SHAKE, chance(6))
    cents, push = %i[cents push].map { |name| TIMES.map { shaking.public_send(name, it) } }

    assert_operator likeness(cents, push), :>, 0.8
    assert_operator likeness(cents, push), :<, 0.9999
  end

  def test_a_shake_reaches_the_note
    still, shaken = [0.0, 100.0].map { |width| levels(HORN.with(harmonics: [1.0], shake: SHAKE.with(width:, after: 0.05), human: 0)) }

    assert_equal still.first(400), shaken.first(400)
    refute_in_delta still.fetch(1207), shaken.fetch(1207), 0.01
  end

  def test_the_players_of_a_section_start_and_stop_apart_within_the_note
    seats = Section.new(5, 20.0).seats(3.0, chance(7))
    lags = %i[late early].map { |name| seats.map(&name) }

    lags.each do |lag|
      assert_equal [0.0, 5], [lag.min, lag.uniq.size]
      assert_operator lag.max, :<=, 0.15
    end
    refute_equal(*lags)
  end

  def test_everyone_gets_to_play_most_of_a_short_note = assert_equal 0.01, Section.new(20, 20.0).seats(0.06, chance(8)).map(&:late).max.round(9)

  def test_an_exact_section_starts_and_stops_together = assert_equal [[0.0, 0.0]], Section.new(5, 20.0).seats(3.0, chance(9, human: 0.0)).map { [it.late, it.early] }.uniq

  def test_the_players_of_a_section_differ_in_brightness
    tones = Array.new(5) { |seed| Unsteadiness.new(chance(seed)) }.map { |player| TIMES.sum { player.tilt(it) } / TIMES.size }

    assert_operator tones.max - tones.min, :>, 0.5
  end

  def test_the_seed_and_the_variation_choose_how_its_played
    shaken = HORN.with(shake: SHAKE)

    assert_equal levels(shaken), levels(shaken)
    assert_equal 3, [levels(shaken), levels(shaken, seed: 2), levels(shaken.varied(1))].uniq.size
  end

  def test_someone_far_from_exact_still_plays_a_note = assert levels(HORN.with(human: 4, players: 3, shake: SHAKE.with(after: 0.0), length: 0.1)).all?(&:finite?)

  def test_nobody_is_less_human_than_a_machine = [-0.1, nil, "1"].each { |human| assert_equal "human is a number, 0 or more, and not #{human.inspect}", assert_raises(ArgumentError) { HORN.with(human:) }.message }

  private def chance(seed, human: 1.0) = Chance.new(human, Random.new(seed))

  private def levels(sound, seed: 1) = Foley::Clip.record(sound, Foley::Take.new(rate: RATE, seed:)).levels

  private def power(levels) = levels.sum { it * it } / levels.size

  private def centered(levels) = (levels.sum / levels.size).then { |mean| levels.map { it - mean } }

  # How alike two lists are, from -1 to 1.
  private def likeness(one, other) = one.zip(other).sum { |a, b| a * b } / one.size / Math.sqrt(power(one) * power(other))

  # The standard deviation of +sizes+, as a share of their mean.
  private def unevenness(sizes) = Math.sqrt(power(centered(sizes.map(&:to_f)))) / (sizes.sum.fdiv(sizes.size))

  # The parts of +levels+ from each time it rises through 0 to the next.
  private def turns_of(levels) = levels.slice_when { |before, after| before.negative? && !after.negative? }.to_a[1..-2]

  # How loud the eighth harmonic is beside the first, 10 milliseconds from +time+ on.
  private def brightness(sound, time) = average(sound, 1600.0, time) / average(sound, 200.0, time)

  # How loud the eighth harmonic is beside the first in +levels+, for 10 milliseconds.
  private def brightness_of(levels, time) = levels[(time * RATE).round, 80].then { |part| spin(part, 1600.0).abs / spin(part, 200.0).abs }

  # How loud the sine at +hertz+ is, 10 milliseconds from +time+ on, in 8 plays.
  private def average(sound, hertz, time) = (1..8).sum { spin(levels(sound.varied(it))[(time * RATE).round, 80], hertz).abs } / 8

  # How far in its turn the note is after 50 milliseconds, in radians, in 8 plays.
  private def lag(sound) = (1..8).sum { spin(levels(sound.varied(it))[400, 80], 200.0).arg } / 8

  private def spin(levels, hertz) = 2 * levels.each_with_index.sum { |level, index| level * Complex.polar(1.0, -TURN * hertz * index / RATE) } / levels.size
end
