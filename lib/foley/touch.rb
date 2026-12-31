# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Touch
    OCTAVE = Decibels.of(2.0)

    def initialize(shake, chance)
      @scoop = Scoop.drawn(chance)
      @unsteadiness = Unsteadiness.new(chance)
      @shaking = Shaking.of(shake, chance)
      @stirring = Stirring.new(chance)
    end

    def on(note, time) = colored(@stirring.on(note.bent(cents(time)), time), time)

    private def colored(note, time) = note.louder(loudness(time)).tilted(octave(time))

    private def cents(time) = [@scoop, @unsteadiness, @shaking].sum { it.cents(time) }

    private def loudness(time) = @unsteadiness.loudness(time) + @shaking.push(time)

    private def octave(time) = (@unsteadiness.tilt(time) + @shaking.push(time)) / OCTAVE
  end

  private_constant :Touch
end
