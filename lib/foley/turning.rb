# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Turning
    UNEVEN = 0.01 # The speed then varies by a tenth. Six violinists' varied by 0.92 in 6.65 turns a second (Yang, Chew, and Rajab, Vibrato Performance Style, 2013, Table 3).

    def initialize(shake, chance)
      @speed = shake.speed
      @after = shake.after
      @late = chance.wander(UNEVEN)
    end

    def wave(time, lag) = Curve.sine(1.0, turns(time) - lag)

    private def turns(time)
      # With a speed that varied, the turns before `time` would have to be added up.
      @speed * (time - @after - @late.at(time))
    end
  end

  private_constant :Turning
end
