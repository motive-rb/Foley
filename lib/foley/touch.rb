# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Touch
    OCTAVE = Decibels.of(2.0)

    def self.of(shake, chance) = new(Scoop.drawn(chance), Unsteadiness.new(chance), Shaking.of(shake, chance))

    def initialize(scoop, unsteadiness, shaking)
      @scoop = scoop
      @unsteadiness = unsteadiness
      @shaking = shaking
    end

    def cents(time) = [@scoop, @unsteadiness, @shaking].sum { it.cents(time) }

    def loudness(time) = @unsteadiness.loudness(time) + @shaking.push(time)

    def octave(time) = (@unsteadiness.tilt(time) + @shaking.push(time)) / OCTAVE
  end

  private_constant :Touch
end
