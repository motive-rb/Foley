# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Stirring
    DECIBELS = 0.25
    HIGHEST = 24

    def self.spread(number) = DECIBELS * Math.sqrt([number, HIGHEST].min)

    def initialize(chance)
      @chance = chance
      @wanders = []
    end

    def on(note, time) = note.weighted { share(it, time) }

    def share(number, time) = Decibels.factor(wander(number).at(time))

    private def wander(number) = @wanders[number - 1] ||= @chance.wander(Stirring.spread(number))
  end

  private_constant :Stirring
end
