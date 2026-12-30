# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Sines
    def initialize(loudnesses) = @highest_first = loudnesses.reverse

    def at(phase)
      angle = Curve::TURN * phase
      summed(2 * Math.cos(angle)) * Math.sin(angle)
    end

    private def summed(doubled)
      # Clenshaw's recurrence adds up any number of harmonics with one sine and one
      # cosine.
      sum = above = 0.0
      @highest_first.each { |loudness| sum, above = loudness + (doubled * sum) - above, sum }
      sum
    end
  end

  private_constant :Sines
end
