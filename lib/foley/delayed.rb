# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Delayed < Measured.define(:sound, :seconds, but: [:sound])
    include Sound

    def initialize(sound:, seconds:)
      Take.check(delayed: seconds)
      raise ArgumentError, "can't delay a sound by #{seconds} seconds: to start it before another, delay the other" if seconds.negative?

      super
      Sound.check(sound)
    end

    def voice(take)
      voice = take.render(sound)
      # If the silence lengthened the lead too, a desk would start the sound that
      # much earlier, and nobody would hear the delay.
      voice.delayed(take.round(seconds)).with(lead: voice.lead)
    end
  end

  private_constant :Delayed
end
