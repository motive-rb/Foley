# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# How loud sounds are, by ITU-R BS.1770-6. A meter that EBU Tech 3341 accepts
# is off by 0.1 at most.
class LevelTest < Minitest::Test
  RATE = 16_000
  SILENT = -Float::INFINITY

  # By the standard, a sine wave of 997 Hz at full scale, from one speaker.
  def test_a_tone_at_full_scale_from_one_speaker_is_3_decibels_below_0 = assert_in_delta(-3.01, level(tone(0.0, seconds: 0.5, rate: 48_000), rate: 48_000).loudness, 0.01)

  def test_a_tone_is_as_loud_at_any_rate = [16_000, 22_050, 44_100, 48_000, 96_000].each { |rate| assert_in_delta(-23.0, both(tone(-23.0, seconds: 0.5, rate:), rate:).loudness, 0.1, rate) }

  # What the standard's gains for 48 kHz do to each pitch, in decibels.
  def test_a_low_note_is_quieter_than_a_high_one_at_the_same_level = { 50.0 => -3.93, 997.0 => 0.69, 3500.0 => 3.91 }.each { |pitch, change| assert_in_delta(-23.7 + change, level(tone(-20.0, pitch:, seconds: 0.5)).loudness, 0.1, pitch) }

  def test_a_quiet_stretch_doesnt_make_a_mix_quieter
    mix = in_turn(tone(-20.0, seconds: 3.0), tone(-33.0, seconds: 3.0))

    assert_in_delta(-23.2, level(mix).loudness, 0.1)
  end

  def test_a_stretch_is_as_loud_as_what_plays_in_it
    level = both(in_turn(tone(-30.0), tone(-20.0), tone(-40.0)))

    assert_in_delta(-20.0, level.loudness(during: 1.0..2.0), 0.1)
    assert_in_delta(-30.0, level.loudness(during: ..1), 0.1)
    assert_in_delta(-40.0, level.loudness(during: (2.1..)), 0.1)
    assert_in_delta(-40.0, level.loudness(during: 2.1..99.0), 0.1)
  end

  def test_silence_answers_that_its_silent
    silence = level(Foley::Clip.new([0.0] * RATE))

    assert_equal [SILENT] * 4, [silence.loudness, silence.loudness(during: 0.2..0.3), level(Foley::Clip.new([])).loudness, Foley::Level.of([], rate: RATE).loudness]
  end

  def test_a_stretch_with_nothing_in_it_is_silent = [3.0..4.0, 0.7..0.2, 0.5..0.5].each { assert_equal SILENT, level(tone(-20.0)).loudness(during: it) }

  def test_a_sound_shorter_than_400_milliseconds_is_as_loud_as_with_silence_after_it
    blip = tone(-20.0, seconds: 0.1)
    followed = in_turn(blip, Foley::Clip.new([0.0] * (RATE * 3 / 10)))

    assert_in_delta(-26.0, both(blip).loudness, 0.1)
    assert_in_delta both(followed).loudness, both(blip).loudness, 0.001
    assert_in_delta both(blip).loudness, both(tone(-20.0)).loudness(during: 0.5..0.6), 0.1
  end

  def test_what_the_last_whole_block_leaves_over_isnt_counted = assert_in_delta level(tone(-30.0, seconds: 0.4)).loudness, level(in_turn(tone(-30.0, seconds: 0.4), tone(-10.0, seconds: 0.05))).loudness, 1e-9

  def test_what_nobody_hears_above_24_kilohertz_isnt_counted
    rate = 96_000
    whistle = tone(-10.0, pitch: 40_000.0, seconds: 0.5, rate:)
    whistled = tone(-20.0, seconds: 0.5, rate:).levels.zip(whistle.levels).map(&:sum)

    assert_in_delta(-23.0, level(Foley::Clip.new(whistled), rate:).loudness, 0.1)
  end

  def test_each_speaker_adds_its_power
    loud = tone(-20.0)
    short = Foley::Clip.new(loud.levels.first(RATE / 2))
    level = Foley::Level.of([loud, short], rate: RATE)

    assert_in_delta(-20.0, level.loudness(during: ..0.5), 0.1)
    assert_in_delta(-23.0, level.loudness(during: 0.5..), 0.1)
  end

  def test_a_strip_can_be_measured_by_itself
    desk = Foley::Desk.new(seconds: 1.0).play(:lead, tone(-20.0), at: 0.0).play(:pad, tone(-30.0), at: 0.0)
    pad = desk.only(:pad).record(Foley::Take.new(rate: RATE, seed: 1))

    assert_in_delta(-30.0, Foley::Level.of(pad, rate: RATE).loudness, 0.1)
  end

  # How much of a note is left above 200 Hz, in decibels, by its pitch.
  def test_the_notes_below_a_pitch_can_be_left_out = { 100.0 => -48.2, 200.0 => -3.0, 400.0 => 0.0, 3000.0 => 0.0 }.each do |pitch, left|
    level = level(tone(0.0, pitch:))
    whole, above = [level, level.above(200.0)].map { it.loudness(during: 0.5..) }

    assert_in_delta left, above - whole, 0.2, pitch
  end

  def test_whats_left_without_the_low_notes_can_be_asked_all_that_the_whole_can
    bass = tone(-6.0, pitch: 55.0)
    level = level(in_turn(bass, Foley::Clip.new(bass.levels.zip(tone(-20.0).levels).map(&:sum))))
    small = level.above(200.0)

    assert_equal SILENT, small.loudness(during: 0.2..0.9)
    assert_in_delta(-23.0, small.loudness(during: 1.2..), 0.1)
    assert_in_delta(-20.0, small.peak(during: 1.2..1.9), 0.1)
    assert_operator level.loudness, :>, -13.0
  end

  def test_a_pitch_that_isnt_one_is_an_error = assert_raises(TypeError) { level(tone(-20.0)).above(nil) }

  def test_a_stretch_that_isnt_a_range_of_times_is_an_error = [nil, 3.0, "a".."b", (.."b")].each do |given|
    error = assert_raises(TypeError) { level(Foley::Clip.new([])).loudness(during: given) }

    assert_equal "during takes a range of seconds, not #{given.inspect}", error.message
  end

  private def level(clip, rate: RATE) = Foley::Level.of([clip], rate:)

  private def both(clip, rate: RATE) = Foley::Level.of([clip, clip], rate:)

  # A sine wave whose peak is at +decibels+, where 0 is full scale.
  private def tone(decibels, pitch: 997.0, seconds: 1.0, rate: RATE)
    peak = 10 ** (decibels / 20.0)
    Foley::Clip.new(Array.new((seconds * rate).round) { peak * Math.sin(2 * Math::PI * pitch * it / rate) })
  end

  private def in_turn(*clips) = Foley::Clip.new(clips.flat_map(&:levels))
end
