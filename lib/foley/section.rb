# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Section < Data.define(:players, :cents)
    def self.check(players) = (Integer === players && players.positive?) || raise(ArgumentError, "players is a whole number, 1 or more, and not #{players.inspect}")

    def holding(notes, rate, random) = (players == 1) ? Held.new(notes, rate, 0.0) : Unison.new(apart(notes, rate, random))

    private def apart(notes, rate, random) = places(random).map { Held.new(notes, rate / tuning(it), random.rand) }

    private def places(random) = Array.new(players) { (it + random.rand) / players }

    private def tuning(place) = Cents.factor(cents * (place - 0.5))
  end

  private_constant :Section
end
