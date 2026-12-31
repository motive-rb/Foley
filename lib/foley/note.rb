# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Note < Data.define(:pitch, :loudnesses, :way)
    def self.audible(notes, rate)
      # The rest of `notes` are next to the first in time, so a harmonic has faded out
      # before it's too high for the rate.
      notes.first.heard.below(rate / 2.0 / highest(notes))
    end

    def self.highest(notes) = notes.map(&:height).max #: Float

    def initialize(pitch:, loudnesses:, way: OpenAir) = super

    def height = pitch.abs

    def heard = Sines.new(way.heard(pitch, loudnesses))

    def evened = scaled(heard.evenly)

    def blown(breath) = tilted(Math.log2(breath)).scaled(breath)

    def bent(cents) = with(pitch: pitch * Cents.factor(cents))

    def weighted = with(loudnesses: loudnesses.map.with_index(1) { |loudness, number| loudness * yield(number) })

    def scaled(factor) = weighted { factor }

    def louder(decibels) = scaled(Decibels.factor(decibels))

    def tilted(octave) = weighted { it ** octave }
  end

  private_constant :Note
end
