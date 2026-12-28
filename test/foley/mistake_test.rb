# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# What can't be a setting or a sound is an error where it's given, before
# anything is rendered.
class MistakeTest < Minitest::Test
  KNOCK = Foley::Clip.new([1.0, 0.5])
  DESK = Foley::Desk.new(seconds: 1.0)

  # Each place that takes a setting, by the setting's name.
  SETTINGS = {
    gain: [-> { DESK.play(:pad, KNOCK, at: 0.0, gain: it) }, -> { DESK.strip(:pad, gain: it) }, -> { Foley::Fader.new(gain: it) }],
    pan: [-> { DESK.play(:pad, KNOCK, at: 0.0, pan: it) }, -> { Foley::Fader.new(pan: it) }],
    share: [-> { DESK.strip(:pad, share: it) }],
    dips: [-> { DESK.strip(:pad, dips: it) }],
    pitch: [-> { Foley::Filter.new(:lowpass, it, 0.7) }],
    q: [-> { Foley::Filter.new(:lowpass, 400.0, it) }],
    level: [-> { KNOCK.shaped(it) }],
  }.freeze

  # Each place that takes a sound.
  SOUNDS = [
    -> { DESK.play(:pad, it, at: 0.0) },
    -> { KNOCK.over(it) },
    -> { KNOCK.followed_by(it) },
    -> { Foley::Layers.new(it, KNOCK) },
    -> { Foley::Sequence.new(it, KNOCK) },
    -> { Foley::Delayed.new(it, 0.1) },
    -> { Foley::Backward.new(it) },
    -> { Foley::Filtered.new(it, Foley::Filter.new(:lowpass, 400.0, 0.7)) },
    -> { Foley::Shaped.new(it, 1.0) },
    -> { Foley::Varied.new(it, 1) },
    -> { Foley::Landing.new(it, 0.1) },
  ].freeze

  def test_a_setting_thats_no_number_and_cant_move_is_an_error_that_names_it = SETTINGS.each { |name, places| places.product([nil, "0.8"]) { |place, given| assert_refused "#{name} takes a number or anything that answers at(time), not #{given.inspect}", place, given } }

  def test_something_that_isnt_a_sound_is_an_error_where_it_becomes_part_of_one = SOUNDS.product([nil, 3]) { |place, given| assert_refused "#{given.inspect} isn't a sound, which is anything that answers voice(take)", place, given }

  def test_the_error_shows_even_an_object_that_cant_show_itself
    error = assert_raises(TypeError) { KNOCK.over(BasicObject.new) }

    assert_match(/\A#<BasicObject:0x\h+> isn't a sound/, error.message)
  end

  private def assert_refused(message, place, given) = assert_equal(message, assert_raises(TypeError) { place.call(given) }.message)
end
