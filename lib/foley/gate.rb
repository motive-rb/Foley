# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Gate
    OFFSET = -0.691
    SILENCE = 10 ** ((-70 - OFFSET) / 10) #: Float

    def self.mean(powers) = powers.sum.fdiv([powers.size, 1].max)

    def initialize(powers) = @powers = powers.select { it > SILENCE }

    def loudness = OFFSET + (10 * Math.log10(Gate.mean(loud)))

    private def loud
      threshold = Gate.mean(@powers) / 10
      @powers.select { it > threshold }
    end
  end

  private_constant :Gate
end
