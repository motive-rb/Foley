# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Shaped < Measured.define(:sound, :level, but: [:sound])
    include Sound
    include Movable

    def initialize(**)
      super
      Sound.check(sound)
      Setting.check(**settings)
    end

    def voice(take) = take.render(sound).scaled(factor(take, &:level))

    private def settings = { level: }
  end

  private_constant :Shaped
end
