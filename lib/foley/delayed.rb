# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Delayed < Data.define(:sound, :seconds)
    include Sound

    def initialize(sound:, seconds:)
      raise ArgumentError, "can't delay a sound by #{seconds} seconds: to start it before another, delay the other" if seconds.negative?

      super
    end

    def voice(take) = sound.voice(take).delayed(take.round(seconds))
  end
end
