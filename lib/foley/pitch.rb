# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Pitch
    PARTIALS = 1..5
    OVERTONES = 1..8
    HEARD = 0.03
    CLEAR = 0.6

    def initialize(clip, rate:, during: 0.0..)
      @spectrum = Spectrum.new(Span.heard(clip, rate, during), rate)
      @whole = @spectrum.audible
    end

    def cents(from)
      # Looking for the time after which the sound repeats, as YIN does, would fail for a
      # bell, whose partials aren't whole multiples of the lowest, and would find a pitch
      # far below the notes of a chord.
      clearest.map { Cents.between(from, @spectrum.center(it)) }.first
    end

    private def clearest = notes.select { clear?(it) }.max_by(1) { power(it) }

    private def notes = PARTIALS.map { @whole.strongest / it }.select { heard?(it) }

    private def heard?(note) = @spectrum.near(note).power > HEARD * @whole.power

    private def clear?(note) = power(note) > CLEAR * @whole.power

    private def power(note) = OVERTONES.sum(0.0) { @spectrum.near(note * it).power }
  end

  private_constant :Pitch
end
