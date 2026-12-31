# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# The reference shows how to give each tone of a bar a time of its own. This
# runs that example as it's written there, so it can't fall out of step.
class BellExampleTest < Minitest::Test
  RATE = 48_000

  # Each tone's ratio to the pitch, how loud it is, and the seconds in which it
  # falls to 1/e.
  TONES = [[1.0, 0.5, 0.8], [3.9, 0.3, 0.1], [9.2, 0.15, 0.05]].freeze

  def test_each_tone_of_the_example_falls_to_1_over_e_in_its_seconds
    played = Foley::Clip.record(example, Foley::Take.new(rate: RATE, seed: 1)).levels

    assert_equal 2 * RATE, played.size
    assert_in_delta 0.0, played.each_with_index.map { |level, index| (level - expected(index.fdiv(RATE))).abs }.max, 1e-12
  end

  # The bar that the first block of code in Bell's comment makes.
  private def example
    lines = File.readlines(File.expand_path("../../sig/foley/bell.rbs", __dir__))
    code = lines.drop_while { !it.include?("```ruby") }.drop(1).take_while { !it.include?("```") }
    Module.new.module_eval("#{code.map { it.sub(/\A\s*# ?/, '') }.join}\nbar")
  end

  private def expected(time) = TONES.sum { |ratio, level, seconds| level * Math.sin(2 * Math::PI * 220.0 * ratio * time) * Math.exp(-time / seconds) } * [time / 0.002, 1.0].min
end
