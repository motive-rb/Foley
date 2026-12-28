# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Sounds made of other sounds, at 1000 samples a second.
class SoundTest < Minitest::Test
  KNOCK = Foley::Clip.new([1.0, 0.5])
  RATTLE = Foley::Clip.new([0.25, 0.25, 0.25])
  HAT = Foley::Hat.new(decay: 70.0, length: 0.004)

  def setup = @take = Foley::Take.new(rate: 1000, seed: 6)

  def test_layers_start_together_and_last_as_long_as_the_longest
    assert_equal [1.25, 0.75, 0.25], levels(KNOCK.over(RATTLE))
    assert_equal [1.25, 0.75, 0.25], levels(RATTLE.over(KNOCK))
  end

  def test_a_sound_followed_by_another_starts_the_second_where_the_first_ends = assert_equal [1.0, 0.5, 0.25, 0.25, 0.25], levels(KNOCK.followed_by(RATTLE))

  def test_a_sounds_then_is_the_one_every_object_has
    assert_equal Kernel, KNOCK.method(:then).owner
    assert_equal 3, KNOCK.then { it.size + 1 }
    assert_equal [KNOCK], KNOCK.then.to_a
  end

  def test_a_delayed_sound_is_silent_first = assert_equal [0.0, 0.0, 1.0, 0.5], levels(KNOCK.delayed(0.002))

  def test_a_sound_delayed_by_nothing_starts_at_once = assert_equal KNOCK.levels, levels(KNOCK.delayed(0))

  def test_a_sound_cant_be_delayed_by_less_than_nothing
    error = assert_raises(ArgumentError) { KNOCK.delayed(-0.5) }

    assert_equal "can't delay a sound by -0.5 seconds: to start it before another, delay the other", error.message
  end

  def test_a_sound_plays_backward_from_its_last_level_to_its_first = assert_equal levels(HAT).reverse, levels(HAT.backward)

  def test_a_sound_goes_through_a_filter_that_moves_by_the_sounds_time
    opening = Foley::Filter.new(:lowpass, Knob.new { 100.0 + (50_000.0 * it) }, 0.7)
    desk = Foley::Desk.new(seconds: 0.02).play(:hats, HAT.followed_by(RATTLE).through(opening), at: 0.01)

    assert_equal [*[0.0] * 10, *opening.apply(Foley::Clip.new(levels(HAT.followed_by(RATTLE))), @take).levels, *[0.0] * 3], desk.record(@take).first.levels
  end

  def test_a_level_that_moves_shapes_a_sound_by_the_sounds_time
    level = Knob.new { it * 100 }
    left, = Foley::Desk.new(seconds: 0.02).play(:rattles, RATTLE.followed_by(RATTLE).shaped(level), at: 0.01).record(@take).map(&:levels)

    [0.0, 0.0, 0.025, 0.05, 0.075, 0.1, 0.125, 0.0].zip(left[9..]) { |expected, heard| assert_in_delta expected, heard, 1e-12 }
    assert_equal [0.0, 0.005, 0.01], level.asked
  end

  def test_a_level_that_doesnt_move_makes_a_sound_as_much_louder = assert_equal [[2.0, 1.0]] * 2, [2, Knob.new { 2 }].map { levels(KNOCK.shaped(it)) }

  def test_sounds_of_one_kind_share_their_noise_until_one_is_varied
    assert_equal levels(HAT.shaped(2)), levels(HAT.over(HAT))
    assert_equal levels(HAT).zip(HAT.voice(@take.varied(1)).levels).map(&:sum), levels(HAT.over(HAT.varied(1)))
  end

  def test_a_play_varies_every_sound_in_a_layer
    play = Foley::Desk.new(seconds: 0.004).play(:hats, HAT.over(HAT.varied(1)), at: 0.0, variation: 2)
    parts = [@take.varied(2), @take.varied(2).varied(1)].map { HAT.voice(it).levels }

    assert_equal parts.transpose.map(&:sum), play.record(@take).first.levels
  end

  def test_a_sound_made_of_others_goes_wherever_an_instrument_does
    door = KNOCK.followed_by(RATTLE).delayed(0.001).over(HAT)
    expected = [0.0, 1.0, 0.5, 0.25, 0.25, 0.25].zip([*levels(HAT), 0.0, 0.0]).map(&:sum)

    assert_equal expected, Foley::Clip.record(door, @take).levels
    assert_equal [expected] * 2, Foley::Desk.new(seconds: 0.006).play(:doors, door, at: 0.0).record(@take).map(&:levels)
  end

  def test_a_sound_made_of_others_is_a_value
    door = KNOCK.followed_by(HAT.delayed(0.5)).over(RATTLE)

    assert_equal KNOCK.followed_by(HAT.with(length: 0.004).delayed(0.5)).over(RATTLE), door
    refute_equal KNOCK.followed_by(HAT.with(length: 0.005).delayed(0.5)).over(RATTLE), door
  end

  def test_only_as_much_of_each_part_is_rendered_as_is_heard
    parts = Array.new(3) { Ramp.new(size: 4) }
    first, second, under = parts
    Foley::Desk.new(seconds: 0.006).play(:ramps, first.followed_by(second).over(under.delayed(0.004)), at: 0.0).record(@take)

    assert_equal [[0, 1, 2, 3], [0, 1], [0, 1]], parts.map(&:asked)
  end

  private def levels(sound) = sound.voice(@take).levels
end
