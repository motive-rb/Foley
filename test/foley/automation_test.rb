# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class AutomationTest < Minitest::Test
  Automation = Foley.const_get(:Automation)

  def test_gives_the_answer_itself_at_the_times_it_asks_for = assert_equal [0.0, 0.25, 1.0], [0.0, 0.5, 1.0].map { squared.at(it) }

  def test_moves_in_a_straight_line_between_two_answers = assert_in_delta (0.25 * (0.5 ** 2)) + (0.75 * (0.505 ** 2)), squared.at(0.50375), 1e-12

  def test_whole_numbers_move_as_decimals_do = assert_in_delta 1.5, Automation.new { |time| (time * 200).round }.at(0.0075), 1e-12

  def test_asks_every_5_milliseconds_and_once_for_each_time
    times = []
    automation = Automation.new { |time| (times << time).size }
    2.times { [0.0, 0.001, 0.0099, 0.004].each { automation.at(it) } }

    assert_equal [0.0, 0.005, 0.01], times
  end

  def test_blends_what_the_block_makes_of_two_answers = assert_in_delta 7.0, Automation.new { |time| [time, 1.0] }.blend(0.0025) { |time, one| (time * 400) + (one * 6) }, 1e-12

  private def squared = Automation.new { |time| time ** 2 }
end
