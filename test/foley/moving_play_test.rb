# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Plays whose gain and place move while they sound. The sound is a steady level
# of 1, so that each sample is the gain there, at 1000 samples a second.
class MovingPlayTest < Minitest::Test
  Fader = Foley.const_get(:Fader)
  STEADY = Foley::Clip.new([1.0] * 500)

  def test_a_gain_moves_by_the_sounds_time_and_not_the_mixs
    left, right = play(at: 0.25, gain: Knob.new { 2 * it })

    [0.0, 0.0, 0.2, 0.5].zip(left.values_at(249, 250, 350, 500)) { |expected, level| assert_in_delta expected, level, 1e-12 }
    assert_equal left, right
  end

  def test_the_sounds_time_starts_with_the_sound_even_before_the_mix_does = assert_in_delta 0.4, play(at: -0.1, gain: Knob.new { 2 * it }).first[100], 1e-12

  def test_a_sound_crosses_from_one_side_to_the_other
    crossing = play(at: 0.0, pan: Knob.new { (4 * it) - 1 })

    [[0, -1.0], [125, -0.5], [250, 0.0], [400, 0.6]].each do |index, pan|
      Fader.new(pan:).stereo.zip(crossing) { |factor, levels| assert_in_delta factor, levels[index], 1e-12 }
    end
  end

  def test_a_gain_that_jumps_gets_there_in_5_milliseconds_and_doesnt_click
    jumping = play(at: 0.0, gain: Knob.new { (it < 0.1) ? 0.0 : 1.0 }).first

    [0.0, 0.2, 0.4, 0.6, 0.8, 1.0].zip(jumping.slice(95..100)) { |expected, level| assert_in_delta expected, level, 1e-12 }
  end

  def test_a_gain_and_a_pan_that_could_move_and_dont_sound_as_numbers_do = assert_equal play(at: 0.1, gain: 0.7, pan: -0.3), play(at: 0.1, gain: Knob.new { 0.7 }, pan: Knob.new { -0.3 })

  def test_asks_once_for_each_time_and_not_for_what_the_mix_cuts_off
    gain, pan = [0.7, -0.3].map { |number| Knob.new { number } }
    play(at: 0.985, gain:, pan:)

    assert_equal [gain.asked.uniq, gain.asked], [gain.asked, pan.asked]
    assert_equal [0.0, 0.005, 0.01, 0.015], gain.asked.first(4)
    assert_operator gain.asked.last, :<=, 0.025
  end

  def test_at_a_time_a_moving_fader_is_one_that_stays_there = assert_equal Fader.new(gain: 0.5, pan: -0.5), Fader.new(gain: Knob.new { it }, pan: Knob.new { it - 1 }).at(0.5)

  # The left and the right of a mix a second long with STEADY in it.
  private def play(at:, **) = Foley::Desk.new(seconds: 1.0).play(:hum, STEADY, at:, **).record(Foley::Take.new(rate: 1000, seed: 1)).map(&:levels)
end
