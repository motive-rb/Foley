# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# The highest level that's played, between the samples too, by the signals with
# which EBU Tech 3341 tests a meter. One that it accepts reads at most 0.2 high
# and 0.4 low.
class PeakTest < Minitest::Test
  RATE = 48_000
  SILENT = -Float::INFINITY

  # Sine waves, by how many samples each cycle has and where in it they start, in
  # degrees. None of the samples has to be at the top of the wave.
  { "15" => [4, 0.0], "16" => [4, 45.0], "17" => [6, 60.0], "18" => [8, 67.5] }.each do |signal, (cycle, phase)|
    define_method(:"test_signal_#{signal}_peaks_at_minus_6") { assert_peak(-6.0, wave(cycle, phase)) }
  end

  def test_signal_19_peaks_at_3_above_full_scale = assert_peak(3.0, wave(4, 45.0, height: 1.41))

  # A wave with one cycle that's twice as high, sampled a quarter of a sample later
  # each time.
  4.times { |quarters| define_method(:"test_signal_#{20 + quarters}_peaks_at_0") { assert_peak 0.0, burst(quarters / 4.0) } }

  # FFmpeg measures 1.1 for this sound, whose highest sample is at -1.
  def test_a_bright_sound_plays_higher_than_its_samples
    square = Foley::Tone.new(wave: :square, from: 1500, to: 1500, length: 0.05, attack: 0.01)

    assert_in_delta 1.1, peak(Foley::Clip.record(square, Foley::Take.new(rate: RATE, seed: 1)).normalized(10 ** (-1 / 20.0))), 0.1
  end

  def test_a_sample_counts_as_it_is = assert_in_delta(-6.02, peak(Foley::Clip.new([0.0, -0.5, 0.0])), 0.01)

  def test_the_peak_is_the_same_at_any_rate = [8000, 44_100, 96_000].each { |rate| assert_in_delta(-6.1, Foley::Level.of([wave(8, 67.5)], rate:).peak, 0.1, rate) }

  def test_the_peak_is_that_of_the_loudest_speaker = assert_in_delta(-6.02, Foley::Level.of([Foley::Clip.new([0.1]), Foley::Clip.new([0.5])], rate: RATE).peak, 0.01)

  def test_a_stretch_peaks_where_whats_played_in_it_does
    clip = Foley::Clip.new(wave(4, 45.0, height: 0.1).levels + wave(4, 45.0, height: 0.5).levels)
    half = clip.size / 2.0 / RATE

    assert_in_delta(-20.0, peak(clip, during: ..(half * 0.9)), 0.1)
    assert_in_delta(-6.0, peak(clip, during: half..), 0.1)
  end

  # The start of a stretch isn't the start of the sound, so nothing jumps there.
  def test_where_a_stretch_starts_and_ends_adds_nothing = [0.0040, 0.0041].each { |time| assert_in_delta(-6.0, peak(wave(8, 0.0), during: time..(time + 0.002)), 0.1) }

  def test_a_sound_that_starts_at_once_jumps = assert_operator(peak(Foley::Clip.new([1.0] * 100)), :>, 0.5)

  # Most levels are only worked out nearly, and those that can't be the highest are
  # left out.
  def test_no_level_thats_left_out_is_higher = { noise: noise(1200), tone: wave(218, 0.0).levels.first(1200), quiet: noise(700).map { it * 1e-310 }, loud: noise(700).map { it * -40.0 }, short: noise(8), fading: noise(1200).each_with_index.map { |level, index| level / (index + 1) } }.each do |name, levels|
    every = played(levels)

    [[0, levels.size], [3, levels.size / 2], [levels.size / 2, (levels.size / 2) + 1]].each do |first, last|
      highest = 20 * Math.log10(every[first...last].max)

      assert_equal highest, peak(Foley::Clip.new(levels), during: (first.fdiv(RATE))..(last.fdiv(RATE))), "#{name} from #{first} up to #{last}"
    end
  end

  def test_silence_has_the_peak_of_silence
    assert_equal [SILENT] * 2, [peak(Foley::Clip.new([0.0] * 100)), peak(Foley::Clip.new([]))]
    assert_equal SILENT, Foley::Level.of([], rate: RATE).peak
    assert_equal SILENT, peak(Foley::Clip.new([1.0]), during: 1.0..2.0)
  end

  def test_a_stretch_that_isnt_a_range_of_times_is_an_error = assert_raises(TypeError) { peak(Foley::Clip.new([1.0]), during: 3.0) }

  # The highest level from each sample up to the next, all worked out exactly.
  private def played(levels)
    places = Foley.const_get(:Interpolation).new(RATE).places
    [*[0.0] * 11, *levels, *[0.0] * 12].each_cons(24).map { |near| [near[11], *places.map { it.level(near) }].map(&:abs).max }
  end

  private def noise(size, random = Random.new(3)) = Array.new(size) { (random.rand * 2) - 1 }

  private def assert_peak(expected, clip) = assert_includes((expected - 0.4)..(expected + 0.2), peak(clip))

  private def peak(clip, **) = Foley::Level.of([clip], rate: RATE).peak(**)

  # A hundred cycles, which fade in and out.
  private def wave(cycle, phase, height: 0.5) = faded(Array.new(cycle * 100) { height * sine((it.to_f / cycle) + (phase / 360)) })

  # Cycles of 6 samples and, in the middle, one of 4.
  private def burst(offset)
    levels = Array.new(604) do |index|
      place = index + offset - 300
      place.between?(0, 4) ? sine(place / 4) : 0.5 * sine((place.negative? ? place : place - 4) / 6)
    end
    faded(levels)
  end

  private def sine(turns) = Math.sin(2 * Math::PI * turns)

  private def faded(levels) = Foley::Clip.new(levels.each_with_index.map { |level, index| level * [index / 40.0, (levels.size - 1 - index) / 40.0, 1.0].min })
end
