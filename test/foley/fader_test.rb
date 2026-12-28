# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class FaderTest < Minitest::Test
  Fader = Foley.const_get(:Fader)

  def test_sends_its_gain_alone_to_one_channel = assert_equal [0.5], Fader.new(gain: 0.5, pan: 1.0).factors(1)

  def test_is_at_unity_gain_in_the_middle_unless_told = assert_equal Fader.new(gain: 1.0, pan: 0.0), Fader.new

  def test_the_middle_leaves_each_side_as_loud_as_the_sound = assert_equal [1.0, 1.0], Fader.new.factors(2)

  def test_equal_power_keeps_a_sounds_power_wherever_it_is = [-1.0, -0.3, 0.0, 0.8].each { |pan| assert_in_delta 0.5, Fader.new(gain: 0.5, pan:).factors(2).sum { it ** 2 } }

  def test_all_the_way_to_one_side_is_3_decibels_louder_there_and_silent_on_the_other
    left, right = Fader.new(pan: -1.0).factors(2)

    assert_in_delta 3.01, 20 * Math.log10(left)
    assert_in_delta 0.0, right
  end

  def test_the_right_mirrors_the_left = assert_equal Fader.new(pan: 0.3).factors(2), Fader.new(pan: -0.3).factors(2).reverse
end
