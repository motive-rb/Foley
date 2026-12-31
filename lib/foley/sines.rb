# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Sines
    attr_reader :loudnesses

    def initialize(loudnesses)
      @loudnesses = loudnesses
      @highest_first = loudnesses.reverse
    end

    def below(limit) = Sines.new(loudnesses.select.with_index(1) { |_, number| number < limit })

    def strength = Math.sqrt(loudnesses.sum { it * it })

    def evenly = 1.fdiv(loudnesses.sum)

    def at(phase)
      # One stored cycle, read faster or slower, would add false notes between its
      # samples, and would have to be made again whenever a loudness moves.
      angle = Curve::TURN * phase
      summed(2 * Math.cos(angle)) * Math.sin(angle)
    end

    private def summed(doubled)
      # Clenshaw's recurrence, which takes one sine and one cosine for any number of harmonics.
      sum = above = 0.0
      @highest_first.each { |loudness| sum, above = loudness + (doubled * sum) - above, sum }
      sum
    end
  end

  private_constant :Sines
end
