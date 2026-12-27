# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Play < Data.define(:strip, :sound, :at, :gain, :pan, :variation)
    def initialize(gain: 1.0, pan: 0.0, variation: 0, **placement) = super

    def record(take, sides)
      start = take.round(at)
      sides.add(voice(take).levels(sides.room(start)), start, factors(take))
    end

    private def voice(take) = sound.voice(take.varied(variation))

    private def factors(take) = Fader.new(gain:, pan:).smooth.sides(take)
  end
end
