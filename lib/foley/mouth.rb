# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Mouth < Measured.define(:pitch, :vowel, :size, :rough, :attack, :release, :length, :human, :shake, but: [:shake])
    include Sustained

    def initialize(size: 1.0, rough: 0.0, human: 1.0, shake: Shake.new(width: 0.0), **)
      super
      Points.check("hertz", pitch:)
      Vowel.check(vowel)
      Tract.check(size)
      Sustained.check(human, shake)
    end

    def voice(take) = super.map(Growl.new(throat(take), take))

    def seats(chance) = Section.new(1, 0.0).seats(length, chance)

    def note(time) = tract(time).sung(Setting.at(melody, time))

    private def melody = Points.of(pitch)

    private def tract(time) = Tract.new(Vowel.peaks(vowel, time), size)

    private def throat(take) = Throat.new(rough, Chance.new(human, take.stream(self)))
  end
end
