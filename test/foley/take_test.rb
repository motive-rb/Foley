# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class TakeTest < Minitest::Test
  Take = Foley::Take

  def test_gives_the_caller_the_random_numbers_of_its_seed
    random = Random.new(3)
    take = Take.new(rate: 8, seed: 3)

    assert_equal [random.rand, random.rand(2..9)], [take.random.rand, take.random.rand(2..9)]
  end

  def test_a_variation_keeps_the_rate = assert_equal 8, Take.new(rate: 8, seed: 3).varied(2).rate

  def test_the_time_of_a_sample_is_its_index_over_the_rate = assert_in_delta 0.375, Take.new(rate: 8, seed: 1).time(3)

  def test_seconds_turn_into_samples_by_rounding = assert_equal [3, 2, 3], %i[round floor ceil].map { Take.new(rate: 10, seed: 1).public_send(it, 0.26) }
end
