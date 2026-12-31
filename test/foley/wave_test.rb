# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class WaveTest < Minitest::Test
  def test_writes_a_mono_wave_file_of_16_bit_samples
    bytes = Foley::Wave.new([Foley::Clip.new([0.0, 1.0, -1.0, 2.0])], rate: 8000).encoded

    assert_equal ["RIFF", 44, "WAVE", "fmt ", 16, 1, 1, 8000, 16_000, 2, 16, "data", 8, [0, 32_767, -32_767, 32_767]], unpack(bytes)
  end

  def test_interleaves_the_channels_of_a_stereo_file
    bytes = Foley::Wave.new([Foley::Clip.new([0.5, 0.25]), Foley::Clip.new([-0.5, -0.25])], rate: 100).encoded

    assert_equal [2, 100, 400, 4, [16_384, -16_384, 8192, -8192]], unpack(bytes).values_at(6, 7, 8, 9, 13)
  end

  def test_scales_the_loudest_sample_to_loudest_in_decibels
    bytes = Foley::Wave.new([Foley::Clip.new([0.1, -0.2])], rate: 100, loudest: -6).encoded

    assert_equal [8211, -16_422], unpack(bytes).last
  end

  def test_keeps_the_shape_of_a_mix_louder_than_full_scale_under_loudest
    bytes = Foley::Wave.new([Foley::Clip.new([2.0, 1.0]), Foley::Clip.new([-0.5, -2.0])], rate: 100, loudest: -6).encoded

    assert_equal [16_422, -4106, 8211, -16_422], unpack(bytes).last
  end

  def test_cuts_what_a_loudest_above_full_scale_pushes_past_it
    bytes = Foley::Wave.new([Foley::Clip.new([0.25, 1.0, -1.0])], rate: 100, loudest: 6).encoded

    assert_equal [16_345, 32_767, -32_767], unpack(bytes).last
  end

  def test_a_silent_mix_stays_silent_under_loudest
    bytes = Foley::Wave.new([Foley::Clip.new([0.0, 0.0])], rate: 100, loudest: -6).encoded

    assert_equal [0, 0], unpack(bytes).last
  end

  # A square wave plays about 2 decibels higher than its loudest sample, so this
  # fails if `peak` is taken for `loudest`.
  def test_scales_the_highest_level_played_to_peak_in_decibels = [0.1, 5.0].each { |gain| assert_in_delta(-1.0, peak_of(Foley::Wave.new([square(gain), square(gain / 2)], rate: 48_000, peak: -1.0)), 0.001) }

  def test_turns_every_level_by_one_factor_under_peak
    clips = [square(0.5), square(0.25)]
    left, right = unpack(Foley::Wave.new(clips, rate: 48_000, peak: -6).encoded).last.each_slice(2).to_a.transpose

    assert_in_delta 0.0, left.zip(right).map { |loud, quiet| (loud - (2 * quiet)).abs }.max, 1.5
  end

  def test_cuts_what_a_peak_above_full_scale_pushes_past_it
    bytes = Foley::Wave.new([Foley::Clip.new([*[0.0] * 20, 1.0, *[0.0] * 20])], rate: 48_000, peak: 6).encoded

    assert_equal 32_767, unpack(bytes).last.max
  end

  def test_a_silent_mix_stays_silent_under_peak
    bytes = Foley::Wave.new([Foley::Clip.new([0.0, 0.0])], rate: 48_000, peak: -1.0).encoded

    assert_equal [0, 0], unpack(bytes).last
  end

  def test_loudest_and_peak_together_are_an_error
    error = assert_raises(ArgumentError) { Foley::Wave.new([], rate: 48_000, loudest: -1.0, peak: -1.0) }

    assert_equal "loudest and peak each decide how loud the file is, so give one of them", error.message
  end

  def test_a_peak_that_isnt_a_number_is_an_error
    error = assert_raises(TypeError) { Foley::Wave.new([], rate: 48_000, peak: "-1") }

    assert_equal 'peak takes a number of decibels, not "-1"', error.message
  end

  def test_the_file_is_binary = assert_equal Encoding::BINARY, Foley::Wave.new([Foley::Clip.new([])], rate: 1).encoded.encoding

  private def square(gain) = Foley::Clip.record(Foley::Tone.new(wave: :square, from: 1500, to: 1500, length: 0.05, attack: 0.01), Foley::Take.new(rate: 48_000, seed: 1), gain:)

  private def peak_of(wave) = Foley::Level.of(unpack(wave.encoded).last.each_slice(2).to_a.transpose.map { |samples| Foley::Clip.new(samples.map { it / 32_767.0 }) }, rate: 48_000).peak

  private def unpack(bytes) = [*bytes.unpack("a4Va4a4VvvVVvva4V"), bytes.byteslice(44..).unpack("s<*")]
end
