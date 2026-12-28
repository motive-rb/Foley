# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A time can be a whole number, as `attack: 1` is, and a sound is the same with
# it as with the same time written as a Float.
class WholeNumberTest < Minitest::Test
  def setup = @take = Foley::Take.new(rate: 10, seed: 1)

  def test_a_tone_rises_over_a_whole_number_of_seconds = assert_equal tone(1.0), tone(1)

  def test_a_tone_with_an_attack_of_0_still_dies_away = assert_equal tone(0.0), tone(0)

  def test_mastering_fades_over_whole_numbers_of_seconds = assert_equal mastered(1.0, 2.0), mastered(1, 2)

  def test_metal_rings_for_a_whole_number_of_seconds = assert_equal metal(2.0, 1.0), metal(2, 1)

  private def tone(attack) = levels(Foley::Tone.new(wave: :square, from: 2.0, to: 2.0, length: 2.0, attack:))

  private def mastered(fade_in, fade_out) = Foley::Clip.new([0.5] * 40).mastered(Foley::Master.new(fade_in:, fade_out:, drive: 1.0), @take).levels

  private def metal(ring, spread)
    partials = [1.0, 1.5, 2.2].map { Foley::Partial.new(it, 0.3) }
    levels(Foley::Metal.new(pitch: 1.3, partials:, ring:, beat: 0.2, spread:, attack: 0.1, length: 1.0))
  end

  private def levels(sound) = Foley::Clip.record(sound, @take).levels
end
