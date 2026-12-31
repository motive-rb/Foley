# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Wander
    COUNT = 6
    SLOWEST = 0.25
    RANGE = 16.0
    ROOT = Math.sqrt(COUNT / 2.0)

    def self.rate(place) = SLOWEST * (RANGE ** (place / COUNT))

    def initialize(spread, waves)
      @reach = spread / ROOT
      @waves = waves
    end

    def at(time)
      # Filtered noise would depend on the times asked for before, and a random walk
      # would stray without a limit.
      @reach * @waves.sum { |rate, phase| Curve.sine(1.0, (rate * time) + phase) } #: Float
    end
  end

  private_constant :Wander
end
