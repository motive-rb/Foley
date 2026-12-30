# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Horn < Measured.define(:pitch, :harmonics, :breath, :attack, :release, :length, :players, :cents, but: [:players])
    include Instrument

    def self.kept(breath, number) = breath ** (1 + Math.log2(number)) #: Float

    def initialize(players: 1, cents: 20.0, **)
      super
      Setting.check(pitch:, breath:)
      Section.check(players)
    end

    def sounding(take) = Blowing.new(self, take)

    def held(take) = Section.new(players, cents).holding(notes, take.rate, take.stream(self))

    def shape(level, time) = level * envelope(time)

    private def envelope(time) = Curve.rise(time, attack) * Curve.release(time, length, release)

    private def notes = Automation.new { note(it) }

    private def note(time) = Note.new(Setting.at(pitch, time), breathed(blown(time)))

    private def blown(time) = Setting.at(breath, time).clamp(0.0, 1.0)

    private def breathed(breath) = harmonics.map.with_index(1) { |loudness, number| loudness * Horn.kept(breath, number) }
  end
end
