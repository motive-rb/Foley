# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Passage
    attr_reader :limit

    def initialize(levels, interpolation)
      @levels = levels
      @interpolation = interpolation
      @limit = levels.map(&:abs).max.to_f * interpolation.spread
    end

    def lift(peak) = (limit > peak) ? [peak, highest].max : peak

    private def highest = windows.map { @interpolation.highest(it) }.max.to_f

    # The first level is one more than the first sample is interpolated with.
    private def windows = @levels.drop(1).each_cons(Interpolation::SIZE)
  end

  private_constant :Passage
end
