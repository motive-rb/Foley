# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Fourier
    def self.turns(half) = Array.new(half) { Complex.polar(1.0, -Math::PI * it / half) }

    def self.power(number) = number.abs2 #: Float

    def initialize(half)
      @half = half
      @turns = Fourier.turns(half)
      @inner = half.zero? ? self : Fourier.new(half / 2)
    end

    def powers(levels)
      # Foley depends on no gem, and Ruby's standard library has no Fourier transform.
      transform(numbers(levels)).first(@half).map { Fourier.power(it) }
    end

    def transform(numbers) = @half.zero? ? numbers : halves(numbers).map { @inner.transform(it) }.transpose.flatten

    private def numbers(levels) = Array.new(2 * @half) { levels.fetch(it, 0.0).to_c }

    private def halves(numbers)
      pairs = numbers.each_slice(@half).to_a.transpose
      [pairs.map(&:sum), turned(pairs)]
    end

    private def turned(pairs) = pairs.each_with_index.map { |pair, index| pair.reduce(:-) * @turns.fetch(index) }
  end

  private_constant :Fourier
end
