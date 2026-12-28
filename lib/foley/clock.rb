# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Clock
    def initialize(sound, take)
      @sound = sound
      @take = take
    end

    def call(index) = @sound.level(@take.time(index))
  end

  class NoisyClock
    def initialize(sound, take)
      @sound = sound
      @take = take
      @noise = sound.source.new(sound, take)
    end

    def call(index) = @sound.level(@take.time(index), @noise.next)
  end

  module Timed
    include Instrument

    def sounding(take) = Clock.new(self, take)
  end

  module Noisy
    include Instrument

    def sounding(take) = NoisyClock.new(self, take)
  end

  private_constant :Clock, :NoisyClock
end
