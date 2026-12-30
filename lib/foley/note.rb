# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Note < Data.define(:pitch, :loudnesses)
    def self.audible(notes, rate) = notes.first.sines(below: rate / 2.0 / highest(notes))

    def self.highest(notes) = notes.map(&:height).max #: Float

    def height = pitch.abs

    def strength = Math.sqrt(loudnesses.sum { it * it })

    def blown(breath) = tilted(Math.log2(breath)).scaled(breath)

    def bent(cents) = with(pitch: pitch * Cents.factor(cents))

    def scaled(factor) = with(loudnesses: loudnesses.map { it * factor })

    def louder(decibels) = scaled(Decibels.factor(decibels))

    def tilted(octave) = with(loudnesses: loudnesses.map.with_index(1) { |loudness, number| loudness * (number ** octave) })

    def sines(below:) = Sines.new(loudnesses.select.with_index(1) { |_, number| number < below })
  end

  private_constant :Note
end
