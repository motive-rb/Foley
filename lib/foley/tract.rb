# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Tract
    PLAIN = [4500.0, 5500.0, 6500.0, 7500.0].map { Peak.new(it) }.freeze # Those of a plain tube 17 cm long, since Vowel::PEAKS stops at the fourth.
    HIGHEST = 7000.0
    MOST = 1000

    def self.check(size) = Rule.check("size is a number above 0", size) { Numeric === it && it.positive? }

    def self.count(pitch) = (HIGHEST / pitch).clamp(1, MOST).floor

    def initialize(pitches, size)
      @peaks = pitches.map { Peak.new(it) } + PLAIN
      @size = size
    end

    def sung(pitch) = Note.new(pitch, buzz(pitch.abs), self).evened

    def heard(pitch, loudnesses)
      # A filter would need a wave without false notes to start from, and would go on
      # ringing at the peaks of the vowel before.
      loudnesses.map.with_index(1) { |loudness, number| loudness * share(pitch * number * @size) }
    end

    private def share(hertz) = @peaks.inject(1.0) { |share, peak| share * peak.share(hertz) }

    private def buzz(pitch) = Array.new(Tract.count(pitch * @size)) { 1.0 / (it + 1) }
  end

  private_constant :Tract
end
