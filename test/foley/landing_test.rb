# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Sounds that land on their cue by another moment than their start: scissors
# whose blades meet at the third sample, the loudest, at 1000 samples a second.
class LandingTest < Minitest::Test
  SNIP = Foley::Clip.new([0.1, 0.2, 1.0, 0.5]).landing(0.002)
  CLICK = Foley::Clip.new([0.25])

  # What can be made of a snip, and still lands where its blades meet.
  MADE = {
    before_another: SNIP.followed_by(CLICK),
    after_another: CLICK.followed_by(SNIP),
    backward: SNIP.backward,
    shaped: SNIP.shaped(1.0),
    varied: SNIP.varied(1),
  }.freeze

  def setup = @take = Foley::Take.new(rate: 1000, seed: 1)

  def test_at_puts_the_moment_that_lands_there = assert_equal [0.0, 0.1, 0.2, 1.0, 0.5, 0.0], levels(SNIP, at: 0.003).first(6)

  MADE.each { |name, sound| define_method(:"test_a_snip_#{name}_still_lands") { assert_in_delta 1.0, levels(sound, at: 0.01)[10] } }

  def test_a_filtered_snip_still_lands
    filter = Foley::Filter.new(:lowpass, 100.0, 0.7)

    assert_equal SNIP.voice(@take).map(filter.start(1000)).levels, levels(SNIP.through(filter), at: 0.01).slice(8, 4)
  end

  [[SNIP, CLICK], [CLICK, SNIP], [SNIP, SNIP.followed_by(CLICK).landing(0.004)], [SNIP, CLICK.landing(-0.003)]].each_with_index do |(sound, under), index|
    define_method(:"test_layers_land_together_as_two_plays_at_one_time_do_#{index}") do
      apart = [sound, under].map { levels(it, at: 0.005) }

      assert_equal apart.transpose.map(&:sum), levels(sound.over(under), at: 0.005)
    end
  end

  def test_a_layer_still_lands_when_it_goes_into_another_sound = assert_in_delta 1.25, levels(CLICK.followed_by(CLICK.over(SNIP)), at: 0.01)[10]

  def test_a_delayed_snip_is_heard_that_much_later_by_itself_and_in_a_layer
    assert_equal levels(SNIP, at: 0.008), levels(SNIP.delayed(0.003), at: 0.005)
    assert_equal [levels(CLICK, at: 0.005), levels(SNIP, at: 0.008)].transpose.map(&:sum), levels(CLICK.over(SNIP.delayed(0.003)), at: 0.005)
  end

  def test_a_sound_lands_by_the_first_moment_in_it = assert_equal [0.1, 0.2, 1.0, 0.5, 0.25], levels(SNIP.followed_by(CLICK.landing(0.0)), at: 0.002).first(5)

  def test_a_clip_of_a_snip_still_lands_however_its_changed = assert_equal [0.05, 0.1, 0.5, 0.125], levels(recorded(gain: 0.5).faded(0.002, @take), at: 0.002).first(4)

  def test_a_mix_of_clips_still_lands = assert_in_delta 1.0, levels(Foley::Clip.mix([CLICK, recorded], @take, at: [0, 3]), at: 0.01)[10]

  def test_a_mix_that_cuts_off_the_start_of_a_snip_still_lands = assert_in_delta 1.0, levels(Foley::Clip.mix([recorded], @take, at: [-1]), at: 0.01)[10]

  def test_the_echoes_of_a_snip_land_with_it
    room = Foley::Room.new(feedback: 0.72, damping: 0.45, spread: 23, tail: 0.25, level: 0.16)

    assert_equal [recorded.lead] * 2, room.apply(recorded, @take).map(&:lead)
  end

  def test_a_sound_can_be_told_again_what_lands = assert_equal [0.1, 0.2, 1.0, 0.5], levels(SNIP.landing(0.001), at: 0.001).first(4)

  def test_a_sound_can_land_as_it_ends = assert_equal [0.1, 0.2, 1.0, 0.5, 0.0], levels(SNIP.landing(0.004), at: 0.004).first(5)

  def test_a_lead_that_reaches_back_before_the_mix_is_lost_and_the_rest_lands = assert_equal [0.2, 1.0, 0.5, 0.0], levels(SNIP, at: 0.001).first(4)

  def test_a_snip_lands_on_the_very_sample_that_a_click_starts_on = assert_equal [levels(CLICK, at: 0.0104).index(0.25)], [levels(SNIP.landing(0.0016), at: 0.0104).index(1.0)]

  def test_a_gain_that_moves_still_goes_by_the_time_since_the_sound_began = assert_in_delta 0.2, levels(SNIP, at: 0.01, gain: Knob.new { it * 100 })[10], 1e-12

  def test_a_strip_dips_to_its_lowest_when_the_others_sound_lands
    steady = Foley::Clip.new([1.0] * 20)
    desk = Foley::Desk.new(seconds: 0.02).play(:music, steady, at: 0.0).strip(:music, dips: 0.6, under: :effects).play(:effects, SNIP, at: 0.01)

    assert_equal [[0.4, 10]], [desk.only(:music).record(@take).first.levels.each_with_index.min]
  end

  private def recorded(**) = Foley::Clip.record(SNIP, @take, **)

  # The left of a mix with +sound+ in it.
  private def levels(sound, **) = Foley::Desk.new(seconds: 0.02).play(:effects, sound, **).record(@take).first.levels
end
