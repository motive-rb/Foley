# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Scoop
    CENTS = 20.0
    UNEVEN = 0.75
    FALL = 0.05
    SWING = Curve::TURN / 0.3

    def self.drawn(chance) = new(chance.human * chance.near(CENTS, UNEVEN))

    def initialize(cents) = @cents = cents

    def cents(time) = -@cents * Curve.fall(time, FALL) * Math.cos(SWING * time)
  end

  private_constant :Scoop
end
