# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# How loud a clip is at each time, at 1000 samples a second. The step is
# silent for 100 samples and then at full scale for 100.
class FollowerTest < Minitest::Test
  STEP = Foley::Clip.new(([0.0] * 100) + ([1.0] * 100))
  STEADY = Foley::Clip.new([0.5] * 200)

  def test_is_the_root_mean_square_of_the_stretch_with_the_time_at_its_middle
    heard = [0.05, 0.075, 0.1, 0.15].map { follow(STEP).at(it) }

    [0.0, 0.5, Math.sqrt(0.5), 1.0].zip(heard) { |expected, level| assert_in_delta expected, level, 1e-12 }
  end

  def test_a_sine_at_full_scale_is_at_the_root_of_a_half
    sine = Foley::Clip.new(Array.new(1000) { Math.sin(2 * Math::PI * it / 20) })

    assert_in_delta Math.sqrt(0.5), follow(sine, over: 0.2).at(0.5), 1e-12
  end

  def test_a_longer_stretch_counts_what_a_shorter_one_leaves_out = assert_equal([0.0, 0.5], [0.02, 0.2].map { follow(STEP, over: it).at(0.05) })

  def test_what_lies_outside_the_clip_is_silent_in_a_stretch = assert_in_delta 0.5 * Math.sqrt(0.5), follow(STEADY).at(0)

  def test_is_silent_before_the_clip_starts_and_after_it_ends
    levels = [-0.001, 0.2, 5, Float::INFINITY].map { follow(STEADY).at(it) }

    assert_equal [0.0, 0.0, 0.0, 0.0], levels
  end

  def test_an_empty_clip_is_silent = assert_equal 0.0, follow(Foley::Clip.new([])).at(0.0)

  def test_a_stretch_shorter_than_a_sample_holds_one = assert_equal 0.5, follow(STEADY, over: 1e-9).at(0.1)

  def test_a_clip_past_full_scale_is_at_full_scale = assert_equal 1.0, follow(Foley::Clip.new([3.0] * 200)).at(0.1)

  def test_gives_the_same_number_whatever_was_asked_before
    follower = follow(STEP)

    assert_equal(*Array.new(2) { [follower.at(0.075), follower.at(0.15), follower.at(0.01)] })
  end

  def test_between_says_what_silence_and_full_scale_stand_for
    swell = follow(STEADY).between(300, 4000)

    assert_equal([2150.0, 300.0], [0.1, 1.0].map { swell.at(it) })
  end

  def test_full_scale_can_stand_for_the_smaller_number = assert_equal 0.625, follow(STEADY).between(1.0, 0.25).at(0.1)

  def test_between_again_says_it_anew = assert_equal follow(STEADY).between(0, 1), follow(STEADY).between(5, 9).between(0, 1)

  def test_followers_made_the_same_way_of_equal_clips_are_equal
    followers = Array.new(2) { follow(Foley::Clip.new([0.5] * 200)).between(1, 2) }
    filters = followers.map { Foley::Filter.new(:lowpass, it, 0.7) }
    desks = followers.map { Foley::Desk.new(seconds: 1.0).strip(:music, gain: it) }

    [followers, filters, desks].each { assert_equal(1, it.uniq.size) }
  end

  def test_followers_made_otherwise_differ
    others = [follow(STEADY), follow(STEP), follow(STEADY, over: 0.2), STEADY.following(over: 0.1, rate: 2000), follow(STEADY).between(0, 2)]

    assert_equal others, others.uniq
  end

  def test_moves_a_setting_by_a_clip_that_nothing_plays
    desk = Foley::Desk.new(seconds: 0.2).play(:wind, Foley::Clip.new([1.0] * 200), at: 0.0, gain: follow(STEADY).between(0.0, 2.0))

    assert_in_delta 1.0, desk.record(Foley::Take.new(rate: 1000, seed: 1)).first.levels.fetch(100)
  end

  def test_a_stretch_that_isnt_longer_than_nothing_is_a_mistake = [0, -0.1, Float::NAN, Float::INFINITY].each { |over| assert_raises(ArgumentError) { follow(STEADY, over:) } }

  def test_a_stretch_that_isnt_a_number_is_a_mistake = assert_raises(TypeError) { follow(STEADY, over: nil) }

  def test_between_takes_numbers = [[nil, 1.0], [0.0, "1"]].each { |ends| assert_raises(TypeError) { follow(STEADY).between(*ends) } }

  private def follow(clip, over: 0.1) = clip.following(over:, rate: 1000)
end
