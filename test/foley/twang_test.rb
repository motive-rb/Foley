# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A plucked string, checked against the sum of its harmonics, and measured as
# someone who hears it would.
class TwangTest < Minitest::Test
  TURN = 2 * Math::PI
  RATE = 8000
  STRING = Foley::Twang.new(pitch: 196.0, bright: 0.6, place: 0.2, ring: 0.5, length: 0.02)
  GUITAR = [Foley::Resonance.new(100.0, 0.8, 12.0), Foley::Resonance.new(200.0, 0.5, 15.0)].freeze

  # Each of these makes a tone that a mistake in the sum would show: the brightest
  # string, a dull one, its ends, and one that never dies away.
  STRINGS = [
    {},
    { bright: 0.0 },
    { bright: 1.0 },
    { place: 0.0, bright: 1.0 },
    { place: 1.0, bright: 1.0 },
    { ring: Float::INFINITY, bright: 1.0, pitch: 80.0 },
    { ring: 0.0 },
    { pitch: 3000.0 },
    { pitch: 4100.0 },
    { pitch: 0.0 },
  ].freeze

  def setup = @take = Foley::Take.new(rate: RATE, seed: 4)

  def test_a_string_is_the_sum_of_its_harmonics_and_the_noise_of_the_pluck = STRINGS.map { STRING.with(**it) }.each do |twang|
    noise = noise(twang)
    expected = Array.new(160) { harmonics(twang, it.fdiv(RATE)) + noise.fetch(it) }

    expected.zip(levels(twang)) { |level, given| assert_in_delta level, given, 1e-4, twang.inspect }
  end

  def test_its_lowest_tone_falls_to_1_over_e_in_its_ring = [82.41, 196.0, 1046.5, 3520.0].each { |pitch| assert_in_delta 1 / Math::E, fall(note(pitch:), pitch), 0.002, pitch }

  def test_a_harmonic_falls_as_many_times_faster_as_its_number = [2, 3].each { |number| assert_in_delta Math.exp(-number), fall(note(pitch: 196.0), 196.0 * number), 0.002, number }

  def test_plucked_at_its_middle_it_lacks_every_second_harmonic
    odd, even = [[1, 3, 5], [2, 4, 6]].map { |numbers| numbers.map { loudness(note(place: 0.5), 196.0 * it) } }

    assert_operator odd.min, :>, 0.01
    assert_operator even.max, :<, 0.001
  end

  def test_nearer_its_end_its_thinner_and_brighter
    shares = [0.5, 0.3, 0.1, 0.03].map { |place| share(note(place:)) }

    assert_equal shares.sort.reverse, shares
  end

  def test_the_brighter_it_is_the_less_of_it_is_its_lowest_tone
    shares = [0.0, 0.3, 0.6, 0.9].map { |bright| share(note(bright:)) }

    assert_equal shares.sort.reverse, shares
  end

  def test_the_string_stays_within_full_scale = [0.0, 0.5, 0.9, 1.0].product([0.02, 0.2, 0.5]) { |bright, place| assert_operator string(note(bright:, place:, length: 0.1)).map(&:abs).max, :<=, 1.0 }

  def test_its_in_tune_at_every_height = [82.41, 440.0, 1046.5, 2093.0, 3951.07].each { |pitch| assert_in_delta 0.0, cents(note(pitch:, bright: 0.9), pitch), 0.1, pitch }

  def test_the_seed_and_the_variation_change_only_the_start
    one, other = [@take, @take.varied(1)].map { levels(note(length: 0.1), it) }
    apart = one.zip(other).map { |level, varied| (level - varied).abs }

    assert_operator apart.first(40).max, :>, 0.02
    assert_operator apart.max, :<, 0.2
    assert_operator apart.drop(400).max, :<, 1e-5
    assert_equal one, levels(note(length: 0.1), @take)
  end

  def test_a_string_without_a_body_sounds_alone = assert_equal levels(STRING.with(body: [])), levels(STRING)

  def test_a_body_adds_what_each_of_its_resonances_answers_the_string
    alone = Foley::Clip.new(levels(STRING))
    answers = GUITAR.map { Foley::Filter.new(:bandpass, it.pitch, it.q).apply(alone, @take).scaled(it.level).levels }

    alone.levels.zip(*answers).map(&:sum).zip(levels(STRING.with(body: GUITAR))) { |expected, level| assert_in_delta expected, level, 1e-12 }
  end

  def test_a_tone_at_a_resonances_pitch_is_louder_by_its_level = assert_in_delta 1.5, loudness(note(body: [Foley::Resonance.new(196.0, 0.5, 2.0)]), 196.0) / loudness(note, 196.0), 0.01

  def test_the_same_string_on_another_body_is_another_instrument
    guitar = STRING.with(body: GUITAR)

    refute_equal guitar, STRING
    refute_equal levels(guitar), levels(STRING)
    assert_equal guitar, STRING.with(body: GUITAR.map(&:dup))
  end

  private def note(**) = STRING.with(length: 0.7, **)

  private def levels(sound, take = @take) = Foley::Clip.record(sound, take).levels

  # The levels of the string alone, without the noise of the pluck.
  private def string(twang) = levels(twang).zip(noise(twang)).map { |level, drawn| level - drawn }

  private def noise(twang)
    drawn = Foley::WhiteNoise.new(twang, @take)
    Array.new(@take.round(twang.length)) { drawn.next * 0.1 * Math.exp(-it.fdiv(RATE) / 0.004) }
  end

  # The level of the string's harmonics below half the rate, added up.
  private def harmonics(twang, time)
    number = twang.pitch.zero? ? 0 : (RATE / 2 / twang.pitch).floor
    loudnesses = Array.new(number) { twang.bright ** it }
    loudnesses.each.with_index(1).sum(0.0) { |loudness, harmonic| loudness * partial(twang, harmonic, time) } / [loudnesses.sum, 1.0].max
  end

  private def partial(twang, harmonic, time)
    fallen = twang.ring.zero? ? 0.0 : Math.exp(-harmonic * time / twang.ring)
    Math.sin(Math::PI * harmonic * twang.place) * Math.sin(TURN * harmonic * twang.pitch * time) * fallen
  end

  # How much of the tone at +pitch+ is left after one ring.
  private def fall(twang, pitch) = turning(twang, pitch).then { |early, late| late.abs / early.abs }

  # How far the string's lowest tone is from +pitch+, by how far it gets ahead in
  # half a second.
  private def cents(twang, pitch)
    early, late = turning(twang, pitch)
    1200 * Math.log2(1 + ((late / early).arg / (TURN * 0.5 * pitch)))
  end

  # How much of the sound is its lowest tone.
  private def share(twang) = loudness(twang, twang.pitch) / Math.sqrt(string(twang)[400, 800].sum { it * it } / 800)

  private def loudness(twang, pitch) = tone(string(twang), pitch, 0.05).abs

  # The tone at +pitch+ near the start, and half a second later.
  private def turning(twang, pitch) = string(twang).then { |levels| [0.05, 0.55].map { tone(levels, pitch, it) } }

  # The tone at +pitch+ in the tenth of a second +from+ a time: how loud it is, and
  # where in its turn a tone of just that pitch would have started.
  private def tone(levels, pitch, from) = Array.new(800) { swept(levels, pitch, (from * RATE).round + it) * (1 - Math.cos(TURN * it / 800)) }.sum / 400

  private def swept(levels, pitch, index) = Complex.polar(levels.fetch(index), -TURN * pitch * index / RATE)
end
