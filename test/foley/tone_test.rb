# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class ToneTest < Minitest::Test
  Tone = Foley::Tone
  Envelope = Tone.const_get(:Envelope)
  Glide = Tone.const_get(:Glide)

  def setup = @take = Foley::Take.new(rate: 8, seed: 2)

  def test_lasts_the_whole_samples_that_fit_in_its_length = assert_equal 3, tone(:sine, length: 0.49).voice(@take).size

  def test_each_level_is_the_shape_at_the_phase_stepped_to_times_the_envelope
    envelope = Envelope.new(2.0, 4)
    expected = [0.25, 0.5, 0.75, 0.0].each_with_index.map { |phase, index| Math.sin(2 * Math::PI * phase) * envelope.at(index) }

    assert_equal expected, tone(:sine).voice(@take).levels
  end

  def test_a_sine_peaks_a_quarter_of_the_way_through = assert_in_delta 1.0, Tone::SHAPES[:sine].(0.25)

  def test_a_triangle_climbs_from_minus_1_to_1_and_back = assert_equal [-1.0, 0.0, 1.0, 0.0], [0.0, 0.25, 0.5, 0.75].map { Tone::SHAPES[:triangle].(it) }

  def test_a_square_is_six_tenths_high_then_low = assert_equal [0.6, -0.6], [0.25, 0.75].map { Tone::SHAPES[:square].(it) }

  def test_noise_is_white_noise_under_the_envelope
    noise = Foley::WhiteNoise.new(tone(:noise), @take)
    envelope = Envelope.new(2.0, 4)

    assert_equal Array.new(4) { noise.next * envelope.at(it) }, tone(:noise).voice(@take).levels
  end

  def test_the_envelope_rises_over_its_attack_then_falls_to_silence_along_a_square = assert_equal [0.0, 0.5, 1.0, 0.25, 0.0], Array.new(5) { Envelope.new(2.0, 4).at(it) }

  def test_glides_from_one_frequency_to_the_other_exponentially
    glide = Glide.new(tone(:sine, from: 1, to: 4), 8, 4)

    assert_equal [1.0, 1.414, 2.0, 2.828, 4.0], Array.new(5) { (glide.step(it) * 8).round(3) }
  end

  def test_a_wave_it_doesnt_have_is_an_error_where_the_tone_is_made = [:sawtooth, "sine", nil].each { |wave| assert_equal "a tone's wave is :sine, :triangle, :square, or :noise, and not #{wave.inspect}", assert_raises(ArgumentError) { tone(wave) }.message }

  private def tone(wave, from: 2, to: 2, length: 0.5) = Tone.new(wave:, from:, to:, length:, attack: 0.25)
end
