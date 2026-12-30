# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Play < Measured.define(:strip, :sound, :at, :gain, :pan, :variation, but: [:strip, :sound, :variation])
    def initialize(gain: 1.0, pan: 0.0, variation: 0, **placement)
      super
      Sound.check(sound)
      Setting.check(gain:, pan:)
      Take.check(at:)
    end

    def record(take, sides)
      voice = voice(take)
      sides.add(voice, voice.extent.start(take.round(at)), factors(take))
    end

    private def voice(take) = take.varied(variation).render(sound)

    private def factors(take) = Fader.new(gain:, pan:).smooth.sides(take)
  end
end
