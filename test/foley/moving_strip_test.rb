# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Strips whose settings move through a mix a second long, at 1000 samples a
# second. What plays on them is a steady level of 1, so that each sample is the
# gain there.
class MovingStripTest < Minitest::Test
  ROOM = Foley::Room.new(feedback: 0.72, damping: 0.45, spread: 23, tail: 0.25, level: 0.16)
  STEADY = Foley::Clip.new([1.0] * 750)
  KICK = Foley::Clip.new([0.5])

  def setup = @take = Foley::Take.new(rate: 1000, seed: 1)

  def test_a_gain_moves_by_the_mixs_time_and_not_the_sounds
    left, right = record(music(gain: Knob.new { it }))

    [0.0, 0.25, 0.5, 0.999].zip(left.values_at(249, 250, 500, 999)) { |expected, level| assert_in_delta expected, level, 1e-12 }
    assert_equal left, right
  end

  def test_a_share_moves_what_goes_to_the_room = assert_echoes(Array.new(1000) { it / 1000.0 }, share: Knob.new { it })

  def test_the_echoes_turn_up_with_a_gain_that_moves = assert_echoes(Array.new(1000) { it / 2000.0 }, gain: Knob.new { it }, share: 0.5)

  def test_each_strike_dips_as_far_as_the_mix_has_got_to
    levels = record(dipping(dips: Knob.new { it }).play(:kick, KICK, at: 0.3).play(:kick, KICK, at: 0.9)).first

    [0.7, 0.1].zip(levels.values_at(300, 900)) { |expected, level| assert_in_delta expected, level, 1e-12 }
  end

  def test_a_dip_that_gets_deeper_does_so_while_the_strip_comes_back = assert_in_delta 1 - (0.425 * 0.5), record(dipping(dips: Knob.new { it }).play(:kick, KICK, at: 0.3))[0][425], 1e-12

  def test_settings_that_could_move_and_dont_sound_as_numbers_do
    numbers = { gain: 0.7, share: 0.3, dips: 0.6 }
    moving = numbers.transform_values { |number| Knob.new { number } }

    assert_equal(*[numbers, moving].map { |settings| record(dipping(**settings).play(:kick, KICK, at: 0.3).with(room: ROOM)) })
  end

  def test_asks_each_setting_once_for_each_time
    gain, share, dips, pitch = [0.7, 0.3, 0.6, 400.0].map { |number| Knob.new { number } }
    record(dipping(gain:, share:, dips:, filter: Foley::Filter.new(:lowpass, pitch, 0.7)).play(:kick, KICK, at: 0.3).with(room: ROOM))

    [gain, share, dips, pitch].each { |knob| assert_equal [knob.asked.uniq, [0.0, 0.005]], [knob.asked, knob.asked.first(2)] }
  end

  def test_a_strip_told_how_far_to_dip_by_something_that_moves_needs_an_under_too = assert_raises(ArgumentError) { record(music(dips: Knob.new { 0.0 })) }

  def test_at_a_time_a_moving_strip_is_one_that_stays_there
    still = Foley::Strip.new(gain: 0.5, share: 0.25, dips: 1.0, filter: Foley::Filter.new(:lowpass, 400.0, 0.7))
    moving = still.with(gain: Knob.new { it }, share: Knob.new { it / 2 }, dips: Knob.new { it * 2 }, filter: Foley::Filter.new(:lowpass, Knob.new { it * 800 }, 0.7))

    assert_equal [still, Foley::Strip.new], [moving.at(0.5), Foley::Strip.new.at(0.5)]
  end

  # Asserts that music on a strip with +settings+ echoes as +sent+ does.
  private def assert_echoes(sent, **settings)
    dry, wet = [nil, ROOM].map { |room| record(music(**settings).with(room:)) }
    heard = Foley::Clip.new(sent.each_with_index.map { |level, index| (index < 250) ? 0.0 : level })

    dry.flatten.zip(wet.flatten, ROOM.apply(heard, @take).flat_map { it.levels.first(1000) }) { |sound, mixed, echo| assert_in_delta sound + echo, mixed, 1e-12 }
  end

  private def dipping(**) = music(under: :kick, recovery: 0.25, **)

  private def music(**) = Foley::Desk.new(seconds: 1.0).strip(:music, **).play(:music, STEADY, at: 0.25)

  # The left and the right of the music on +desk+.
  private def record(desk) = desk.only(:music).record(@take).map(&:levels)
end
