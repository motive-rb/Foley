# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Shaking
    APART = 0.15 # The mean speeds of six violinists were up to 12.5% from the mean of them all (Yang, Chew, and Rajab, Vibrato Performance Style, 2013, Table 3).
    LAG = 0.1
    DECIBELS = 0.05

    def self.of(shake, chance) = new(varied(shake, chance), chance)

    def self.varied(shake, chance) = shake.with(**shake.to_h.transform_values { chance.near(it, APART) })

    def initialize(shake, chance)
      @width = Widening.new(shake, chance)
      @turning = Turning.new(shake, chance)
      @decibels = chance.human * DECIBELS
      @lag = chance.lean(LAG)
    end

    def cents(time) = @width.at(time) * @turning.wave(time, 0.0)

    def push(time) = @decibels * @width.at(time) * @turning.wave(time, @lag)
  end

  private_constant :Shaking
end
