# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Bringing a mix to a loudness, with its peaks held under a ceiling.
class ReachingTest < Minitest::Test
  RATE = 8000

  def test_a_mix_gets_as_loud_as_asked_with_its_peaks_under_the_ceiling = [-18.0, -14, -11.5].each do |loudness|
    reached = level(level(*drums).reaching(loudness, peak: -1))

    assert_in_delta loudness, reached.loudness, 0.1
    assert_includes(-1.1..-1.0, reached.peak)
  end

  def test_a_mix_is_only_scaled_when_no_peak_would_pass_the_ceiling = [-40.0, -27.0].each do |loudness|
    factors = drums.zip(level(*drums).reaching(loudness, peak: -1.0)).flat_map { |before, after| factors(before, after) }

    assert_in_delta 0.0, factors.max - factors.min, 1e-12
    assert_in_delta loudness, level(*drums).loudness + (20 * Math.log10(factors.first)), 1e-6
  end

  def test_what_no_peak_is_near_is_all_turned_up_alike
    clip = drums.first
    factors = factors(clip, level(clip).reaching(-18.0, peak: -1.0).first)
    away = factors.each_index.select { (it % 2000).between?(400, 1800) }

    assert_equal factors.max, factors.values_at(*away).max
    assert_in_delta 0.0, factors.max - factors.values_at(*away).min, 1e-12
    assert_operator factors.min, :<, factors.max * 0.9
  end

  def test_every_channel_is_turned_down_together
    left, right = drums.zip(level(*drums).reaching(-14.0, peak: -1.0)).map { |before, after| factors(before, after) }

    assert_in_delta 0.0, left.zip(right).map { |one, other| (one - other).abs }.max, 1e-12
  end

  def test_the_gain_never_jumps
    steady = Foley::Clip.new(Array.new(RATE) { (it == 4000) ? 1.0 : 0.1 * Math.sin(it) })
    factors = factors(steady, level(steady).reaching(-20.0, peak: -1.0).first)

    assert_operator factors.each_cons(2).map { |from, to| (from - to).abs }.max, :<, (factors.max - factors.min) / 60
  end

  # A gain that followed the wave would change its shape.
  def test_a_low_tone_keeps_its_shape
    tone = Foley::Clip.new(Array.new(RATE) { Math.sin(2 * Math::PI * 40 * it / RATE) * ((it < 4000) ? 1.0 : 0.5) })
    factors = factors(tone, level(tone).reaching(level(tone).loudness - 2.5, peak: -3.0).first)

    assert_in_delta 0.0, factors[500...3500].minmax.reduce(:-), 0.001
  end

  # The gain moves within one wave of a bass this low, so the first try is off.
  def test_deep_bass_gets_as_loud_as_asked
    booms = Foley::Clip.new(Array.new(RATE) { Math.sin(2 * Math::PI * 30 * it / RATE) * (((it % 2700) < 400) ? 1.0 : 0.05) })

    assert_in_delta(-14.0, level(*level(booms).reaching(-14.0, peak: -1.0)).loudness, 0.1)
  end

  def test_clips_of_different_lengths_stay_as_long_as_they_were_and_land_when_they_did
    long, short = drums
    clips = [long.with(lead: 7), Foley::Clip.new(short.levels.first(3001), 5)]
    reached = level(*clips).reaching(-14.0, peak: -1.0)

    assert_equal [[long.size, 7], [3001, 5]], reached.map { [it.size, it.lead] }
    assert_in_delta(-14.0, level(*reached).loudness, 0.1)
  end

  # Most of this sound is too quiet for the standard to count, until it's turned up.
  def test_a_sound_near_the_quietest_that_counts_gets_as_loud_as_asked
    quiet = Foley::Clip.new(noise(RATE * 2).each_with_index.map { |level, index| level * ((index < RATE) ? 0.0004 : 0.0009) })

    assert_in_delta(-20.0, level(*level(quiet).reaching(-20.0, peak: -1.0)).loudness, 0.1)
  end

  def test_a_mix_can_have_silence_in_it
    clip = drums.first
    paused = Foley::Clip.new(clip.levels + ([0.0] * RATE) + clip.levels)
    reached = level(*level(paused).reaching(-14.0, peak: -1.0))

    assert_in_delta(-14.0, reached.loudness, 0.1)
    assert_operator reached.peak, :<=, -1.0
  end

  def test_any_rate_will_do = [1000, 11_025, 44_100].each do |rate|
    clip = Foley::Clip.new(noise(rate / 2).each_with_index.map { |level, index| (index % (rate / 4) < rate / 20) ? level : level / 10 })
    reached = Foley::Level.of(Foley::Level.of([clip], rate:).reaching(-12.0, peak: -1.0), rate:)

    assert_in_delta(-12.0, reached.loudness, 0.1, rate)
    assert_operator reached.peak, :<=, -1.0, rate
  end

  def test_a_loudness_that_the_peaks_leave_no_room_for_is_an_error
    error = assert_raises(ArgumentError) { level(*drums).reaching(-2.0, peak: -1.0) }

    assert_match(/\Acan't bring the clips to -2.0 LUFS with nothing played above -1.0 dBTP: the nearest they come is -[3-9]\.\d+ LUFS\z/, error.message)
  end

  # The standard counts nothing below -70 LUFS.
  def test_a_loudness_too_quiet_to_count_is_an_error
    error = assert_raises(ArgumentError) { level(*drums).reaching(-80.0, peak: -1.0) }

    assert_match(/ the nearest they come is -(69|70)\.\d+ LUFS\z/, error.message)
  end

  def test_silence_is_an_error = [[], [Foley::Clip.new([])], [Foley::Clip.new([0.0] * RATE)]].each do |silence|
    error = assert_raises(ArgumentError) { level(*silence).reaching(-14.0, peak: -1.0) }

    assert_equal "silence can't be brought to a loudness, -14.0 LUFS or any other", error.message
  end

  def test_what_isnt_a_finite_number_is_an_error
    level = level(*drums)

    assert_equal "loudness takes a number of LUFS, not nil", assert_raises(TypeError) { level.reaching(nil, peak: -1.0) }.message
    assert_equal 'peak takes a number of decibels, not "-1"', assert_raises(TypeError) { level.reaching(-14.0, peak: "-1") }.message
    assert_equal "reaching takes a loudness and a peak that are finite, not -14.0 and Infinity", assert_raises(ArgumentError) { level.reaching(-14.0, peak: Float::INFINITY) }.message
  end

  # To the last bit, for levels that no math library had a part in.
  def test_the_result_is_the_same_on_every_system
    levels = level(*drums).reaching(-13.0, peak: -1.0).flat_map(&:levels)

    assert_equal "68ff022df61a0b61329ac82f71a689658e3d715d85d35863f8d6f531e8ec9cb4", Digest::SHA256.hexdigest(levels.pack("E*"))
  end

  # Hits on a drum, four in each second, over a quiet noise.
  private def drums = [1.0, 0.5].map { |gain| Foley::Clip.new(noise(RATE * 2).each_with_index.map { |level, index| level * gain * ((index % 2000 < 100) ? 0.5 : 0.05) }) }

  private def noise(size, random = Random.new(3)) = Array.new(size) { (random.rand * 2) - 1 }

  # What each level was multiplied by.
  private def factors(before, after) = before.levels.zip(after.levels).reject { |level, _| level.zero? }.map { |level, turned| turned / level }

  private def level(*clips) = Foley::Level.of(clips.flatten, rate: RATE)
end
