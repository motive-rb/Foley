# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class DeskTest < Minitest::Test
  Fader = Foley.const_get(:Fader)
  HAT = Foley::Hat.new(decay: 70, length: 0.5)

  def setup = @take = Foley::Take.new(rate: 4, seed: 1)

  def test_records_each_play_from_its_time_times_its_gain
    desk = desk(seconds: 1.25).play(:drums, clip(1.0, 2.0), at: 0.25, gain: 0.5).play(:drums, clip(1.0), at: 0.5)

    assert_equal [[0.0, 0.5, 2.0, 0.0, 0.0]] * 2, levels(desk)
  end

  def test_a_gain_of_1_leaves_a_sound_in_the_middle_as_loud_as_it_was = assert_equal [[0.1, -0.7]] * 2, levels(desk(seconds: 0.5).play(:drums, clip(0.1, -0.7), at: 0.0))

  def test_pans_a_play_as_a_fader_does = assert_equal Fader.new(gain: 0.5, pan: 0.5).stereo, levels(desk(seconds: 0.25).play(:drums, clip(1.0), at: 0.0, gain: 0.5, pan: 0.5)).flatten

  def test_a_strips_gain_turns_down_every_play_on_it
    desk = desk(seconds: 0.5).play(:bass, clip(1.0), at: 0.0).play(:kick, clip(1.0), at: 0.0).play(:bass, clip(1.0), at: 0.25).strip(:bass, gain: 0.5)

    assert_equal [1.5, 0.5], levels(desk).first
  end

  def test_a_strips_filter_hears_everything_on_the_strip_as_one_sound
    @take = Foley::Take.new(rate: 1000, seed: 1)
    filter = Foley::Filter.new(:lowpass, 100, 0.707)
    desk = desk(seconds: 0.004).strip(:bass, filter:, gain: 0.5).play(:bass, clip(1.0, 0.5), at: 0.0).play(:bass, clip(-0.25), at: 0.002, pan: 1.0).play(:kick, clip(1.0), at: 0.0)
    left, right = Fader.new(gain: -0.25, pan: 1.0).stereo
    expected = [left, right].map { |level| filter.apply(clip(1.0, 0.5, level, 0.0), @take).scaled(0.5).levels }.each { it[0] += 1.0 }

    assert_equal expected, levels(desk)
  end

  def test_cuts_a_sound_off_at_the_end_and_renders_none_of_the_rest
    ramp = Ramp.new(size: 4)

    assert_equal [[0.0, 0.0, 1.0], [0, 1]], [levels(desk(seconds: 0.75).play(:drums, ramp, at: 0.25)).first, ramp.asked]
  end

  def test_a_play_after_the_end_adds_nothing = assert_equal [0.0], levels(desk(seconds: 0.25).play(:drums, clip(1.0), at: 0.75)).first

  def test_a_play_before_the_start_loses_what_comes_before_it = assert_equal [3.0, 4.0, 0.0, 0.0], levels(desk(seconds: 1.0).play(:drums, clip(1.0, 2.0, 3.0, 4.0), at: -0.5)).first

  def test_a_play_over_before_the_start_adds_nothing = assert_equal [0.0, 0.0], levels(desk(seconds: 0.5).play(:drums, clip(1.0, 1.0), at: -1.25)).first

  def test_a_desk_with_nothing_on_it_is_silent = assert_equal [[0.0, 0.0]] * 2, levels(desk(seconds: 0.5))

  def test_each_play_draws_the_noise_of_its_variation = assert_equal HAT.voice(@take.varied(3)).levels, levels(desk(seconds: 0.5).play(:hats, HAT, at: 0.0, variation: 3)).first

  def test_a_play_with_no_variation_draws_what_the_sound_draws_alone = assert_equal HAT.voice(@take).levels, levels(desk(seconds: 0.5).play(:hats, HAT, at: 0.0)).first

  def test_adding_to_a_desk_answers_another_and_renders_nothing
    ramp = Ramp.new(size: 1)
    empty = desk(seconds: 1.0)
    empty.strip(:drums, gain: 0.5).play(:drums, ramp, at: 0.0)

    assert_equal [desk(seconds: 1.0), []], [empty, ramp.asked]
  end

  def test_nothing_can_be_added_to_its_strips_or_plays_in_place
    assert_raises(FrozenError) { desk(seconds: 1.0).plays << :anything }
    assert_raises(FrozenError) { desk(seconds: 1.0).strips[:drums] = :anything }
    assert_raises(FrozenError) { desk(seconds: 1.0).strikes(:drums) << 0.5 }
  end

  def test_a_strip_told_again_keeps_the_settings_it_isnt_told = assert_equal Foley::Strip.new(gain: 0.5), desk(seconds: 1.0).strip(:bass, gain: 0.5).strip(:bass).strips[:bass]

  def test_a_play_puts_its_strip_on_the_desk = assert_equal({ bass: Foley::Strip.new }, desk(seconds: 1.0).play(:bass, HAT, at: 0.0).strips)

  def test_a_play_says_where_it_is_what_sounds_and_when
    play = desk(seconds: 1.0).play(:hats, HAT, at: 0.5, gain: 0.7, pan: -0.3, variation: 2).plays.first

    assert_equal [:hats, HAT, 0.5, 0.7, -0.3, 2], [play.strip, play.sound, play.at, play.gain, play.pan, play.variation]
  end

  def test_two_desks_show_what_changed_between_them
    before = desk(seconds: 1.0).play(:hats, HAT, at: 0.0).play(:hats, HAT, at: 0.5)
    after = desk(seconds: 1.0).play(:hats, HAT, at: 0.0).play(:hats, HAT, at: 0.75).strip(:hats, gain: 0.5)

    assert_equal [[0.75], [0.5]], [(after.plays - before.plays).map(&:at), (before.plays - after.plays).map(&:at)]
    refute_equal before.strips, after.strips
  end

  def test_equal_desks_record_the_same_to_the_last_bit
    loud = { a: 0.1, b: 0.2, c: 0.3 }
    desks = [%i[a b c], %i[c b a]].map { |names| loud.reduce(names.reduce(desk(seconds: 0.25)) { |mix, name| mix.strip(name) }) { |mix, (name, level)| mix.play(name, clip(level), at: 0.0) } }

    assert_equal(*desks)
    assert_equal(*desks.map { levels(it) })
  end

  def test_only_leaves_the_strips_it_names
    desk = band.only(:kick, :hats)

    assert_equal [%i[kick hats], %i[kick hats kick]], [desk.strips.keys, desk.plays.map(&:strip)]
  end

  def test_only_raises_for_a_strip_the_desk_doesnt_have = assert_raises(KeyError) { band.only(:kick, :snare) }

  def test_the_strips_recorded_apart_add_up_to_the_whole
    apart = band.strips.keys.map { levels(band.only(it)).flatten }

    levels(band).flatten.zip(apart.transpose) { |level, parts| assert_in_delta level, parts.sum, 1e-12 }
  end

  private def band = desk(seconds: 1.0).strip(:bass, gain: 0.8).play(:kick, clip(1.0, -0.5), at: 0.0).play(:bass, clip(0.3, 0.4, 0.5), at: 0.0, pan: -0.3).play(:hats, HAT, at: 0.25, pan: 1.0).play(:kick, clip(1.0, -0.5), at: 0.5)

  private def desk(**) = Foley::Desk.new(**)

  private def levels(desk) = desk.record(@take).map(&:levels)

  private def clip(*levels) = Foley::Clip.new(levels)
end
