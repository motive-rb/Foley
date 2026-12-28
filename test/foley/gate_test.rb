# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Which stretches of a mix count toward its loudness, by three of the signals
# with which EBU Tech 3341 tests a meter. Each is given as the loudness of its
# blocks, 10 for each second.
class GateTest < Minitest::Test
  Gate = Foley.const_get(:Gate)

  def test_stretches_much_quieter_than_the_rest_dont_count = assert_in_delta(-23.0, loudness([-36.0] * 100, [-23.0] * 600, [-36.0] * 100), 1e-9)

  def test_silence_doesnt_change_which_stretches_count = assert_in_delta(-23.0, loudness([-72.0] * 100, [-36.0] * 100, [-23.0] * 600, [-36.0] * 100, [-72.0] * 100), 1e-9)

  def test_stretches_nearly_as_loud_as_the_rest_do_count = assert_in_delta(-23.0, loudness([-26.0] * 200, [-20.0] * 201, [-26.0] * 200), 0.1)

  def test_whats_no_louder_than_minus_70_is_silence
    assert_equal(-Float::INFINITY, loudness([-70.1] * 10))
    assert_in_delta(-69.9, loudness([-69.9] * 10))
  end

  private def loudness(*stretches) = Gate.new(stretches.flatten.map { 10 ** ((it + 0.691) / 10) }).loudness
end
