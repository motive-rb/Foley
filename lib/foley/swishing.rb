# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Swishing
    def initialize(swish, take)
      @swish = swish.with(band: swish.band.smooth)
      @take = take
      @size = take.round(swish.length)
      @noise = ColoredNoise.white(swish, take, @swish.band)
    end

    def call(index) = swished(index.to_f / @size)

    private def swished(progress)
      @noise.retune(@swish.pitch(progress), @take.rate)
      @noise.next * Swish.swell(progress)
    end
  end

  private_constant :Swishing
end
