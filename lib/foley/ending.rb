# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Ending
    def initialize(note, seat, chance)
      @stop = note.length - seat.early
      @release = note.release
      @chance = chance
    end

    def level(time) = (time > @stop) ? 0.0 : @chance.curved(left(time))

    def left(time) = @release.zero? ? 1.0 : dying(time)

    private def dying(time) = [Curve.release(time, @stop, @release), 0.0].max
  end

  private_constant :Ending
end
