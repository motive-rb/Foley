# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Section < Data.define(:players, :cents)
    def self.check(players) = (Integer === players && players.positive?) || raise(ArgumentError, "players is a whole number, 1 or more, and not #{players.inspect}")

    def self.alone = [Seat.new(1.0, 0.0, 0.0, 0.0)]

    def seats(length, chance) = (players == 1) ? Section.alone : apart(length, chance)

    private def apart(length, chance) = tuned(chance).then { Lateness.new(players, length, chance).apart(it) }

    private def tuned(chance) = places(chance).map { Seat.new(tuning(it), chance.place, 0.0, 0.0) }

    private def places(chance) = Array.new(players) { (it + chance.place) / players }

    private def tuning(place) = Cents.factor(cents * (place - 0.5))
  end

  private_constant :Section
end
