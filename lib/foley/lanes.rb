# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Lanes
    WIDTH = 32
    HALF = 1 << (WIDTH - 1)
    LIMIT = 560
    ONES = ((1 << (WIDTH * LIMIT)) - 1) / ((1 << WIDTH) - 1)
    TOPS = ONES * HALF

    def self.of(numbers) = new(lifted(numbers) - tops(numbers.size))

    def self.tops(size) = TOPS[0, WIDTH * size]

    # Ruby reads a String of hexadecimal digits into an Integer in linear time.
    def self.lifted(numbers) = digits(numbers.map { it + HALF }).to_i(16)
    private_class_method :lifted

    def self.digits(numbers) = numbers.pack("L<*").reverse.unpack1("H*").to_s
    private_class_method :digits

    def initialize(sum) = @sum = sum

    def *(other) = Lanes.new(sum * other.sum)

    def -@ = Lanes.new(-sum)

    def last_above(number, before) = (raised(number) & Lanes.tops(before)).bit_length.div(WIDTH) - 1

    private def raised(number) = sum + TOPS - (ONES * (number + 1))

    protected attr_reader :sum
  end

  private_constant :Lanes
end
