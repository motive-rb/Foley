# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Lateness
    REACH = 0.075
    SHARE = 1 / 6.0

    def self.drawn(players, most, chance) = behind(Array.new(players) { chance.lean(REACH) }).map { [it, most].min }

    def self.behind(leans) = leans.map { it - leans.min }

    def initialize(players, length, chance)
      most = length * SHARE
      @lags = Array.new(2) { Lateness.drawn(players, most, chance) }
    end

    def apart(seats) = seats.map.with_index { |seat, index| seat.with(late: lag(0, index), early: lag(1, index)) }

    private def lag(side, index) = @lags.fetch(side).fetch(index)
  end

  private_constant :Lateness
end
