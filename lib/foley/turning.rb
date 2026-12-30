# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Turning
    UNEVEN = 0.01

    def initialize(shake, chance)
      @speed = shake.speed
      @after = shake.after
      @late = chance.wander(UNEVEN)
    end

    def wave(time, lag) = Curve.sine(1.0, turns(time) - lag)

    private def turns(time) = @speed * (time - @after - @late.at(time))
  end

  private_constant :Turning
end
