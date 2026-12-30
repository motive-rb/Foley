# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Onset
    SETTLING = 0.05
    UNEVEN = 0.5

    def initialize(note, seat, chance)
      @start = seat.late
      @attack = note.attack
      @chance = chance
      @settling = chance.near([@attack, SETTLING].max, UNEVEN)
    end

    def since(time) = [time - @start, 0.0].max

    def level(time) = (time < @start) ? 0.0 : 1.0 - @chance.curved(left(time))

    def spoken(time) = Curve.rise(since(time), @settling)

    private def left(time) = 1 - Curve.rise(time - @start, @attack)
  end

  private_constant :Onset
end
