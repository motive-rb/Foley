# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Horn < Measured.define(:pitch, :harmonics, :breath, :attack, :release, :length, :players, :cents, :human, :shake, but: %i[players shake])
    include Sustained

    def initialize(players: 1, cents: 20.0, human: 1.0, shake: Shake.new(width: 0.0), **)
      super
      Setting.check(pitch:, breath:)
      Section.check(players)
      Shake.check(shake)
      Chance.check(human)
    end

    def seats(chance) = Section.new(players, cents).seats(length, chance)

    def note(time) = Note.new(Setting.at(pitch, time), harmonics).blown(blown(time))

    private def blown(time) = Setting.at(breath, time).clamp(0.0, 1.0)
  end
end
