# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Section < Data.define(:players, :cents)
    def self.check(players) = Rule.check("players is a whole number, 1 or more", players) { Integer === it && it.positive? }

    def self.alone = [Seat.new(1.0, 0.0, 0.0, 0.0)]

    def seats(length, chance) = (players == 1) ? Section.alone : apart(length, chance)

    private def apart(length, chance) = tuned(chance).then { Lateness.new(players, length, chance).apart(it) }

    private def tuned(chance)
      # Eight players who started at one place in the wave would be 9 decibels louder there.
      places(chance).map { Seat.new(tuning(it), chance.place, 0.0, 0.0) }
    end

    private def places(chance)
      # Drawn freely, two players are often nearly in tune with each other, and evenly
      # spaced, all of them beat at one speed.
      Array.new(players) { (it + chance.place) / players }
    end

    private def tuning(place) = Cents.factor(cents * (place - 0.5))
  end

  private_constant :Section
end
