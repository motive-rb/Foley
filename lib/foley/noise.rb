# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class WhiteNoise
    def initialize(sound, take) = @random = take.stream(sound)

    def next = (@random.rand * 2) - 1
  end

  class Hiss
    def initialize(sound, take)
      @noise = WhiteNoise.new(sound, take)
      @previous = 0.0
    end

    def next
      current = @noise.next
      high = current - @previous
      @previous = current
      high
    end
  end

  class ColoredNoise
    def self.white(sound, take, filter) = new(WhiteNoise.new(sound, take), filter.start(take.rate))

    def initialize(noise, filter)
      @noise = noise
      @filter = filter
    end

    def next = @filter.call(@noise.next)

    def retune(pitch, rate) = @filter.retune(pitch, rate)
  end

  private_constant :ColoredNoise
end
