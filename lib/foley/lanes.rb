# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Lanes
    WIDTH = 32
    HALF = 1 << (WIDTH - 1)
    LIMIT = 560 # Past it, numbers come out wrong without an error. A Passage takes TruePeak::PIECE + (2 * (Interpolation::SIZE - 1)).
    ONES = ((1 << (WIDTH * LIMIT)) - 1) / ((1 << WIDTH) - 1)
    TOPS = ONES * HALF

    def self.of(numbers)
      tops = tops(numbers.size)
      new((Hex.join(numbers) ^ tops) - tops)
    end

    def self.tops(size) = TOPS[0, WIDTH * size]

    def initialize(sum) = @sum = sum

    def *(other) = Lanes.new(sum * other.sum)

    def -@ = Lanes.new(-sum)

    def last_above(number, before) = (raised(number) & Lanes.tops(before)).bit_length.div(WIDTH) - 1

    def numbers = Hex.split((sum + TOPS) ^ TOPS, LIMIT)

    private def raised(number) = sum + TOPS - (ONES * (number + 1))

    protected attr_reader :sum
  end

  private_constant :Lanes
end
