# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class FourierTest < Minitest::Test
  Fourier = Foley.const_get(:Fourier)

  LEVELS = [0.5, -0.25, 1.0, 0.0, -0.75, 0.3, 0.2, -1.0].freeze

  def test_transforms_numbers_as_the_definition_does = Fourier.new(4).transform(LEVELS.map(&:to_c)).each_with_index { |number, frequency| assert_in_delta 0.0, (number - defined(LEVELS, frequency)).abs, 1e-12 }

  def test_silence_makes_up_for_missing_levels
    padded = [*LEVELS.first(5), 0.0, 0.0, 0.0]

    Fourier.new(4).powers(LEVELS.first(5)).each_with_index { |power, frequency| assert_in_delta defined(padded, frequency).abs2, power, 1e-12 }
  end

  private def defined(levels, frequency) = levels.each_with_index.sum { |level, index| level * Complex.polar(1.0, -2 * Math::PI * frequency * index / levels.size) }
end
