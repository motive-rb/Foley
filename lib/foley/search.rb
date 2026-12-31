# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Search
    PARTS = 100
    MORE = (0..60).map { it * PARTS }.freeze
    NEAR = 0.001

    def initialize(gain, &loudness)
      @gain = gain
      @loudness = loudness
    end

    def least(loudness)
      # Halving the whole range could pass over the least. More gain can make a sound
      # quieter, when a stretch that was too quiet to count begins to.
      MORE.find { loud?(it, loudness) }&.then { gain(nearer(it, loudness)) }
    end

    def loudest = gain(MORE.max_by { heard(it) }.to_i)

    private def gain(more) = @gain + more.fdiv(PARTS)

    private def nearer(more, loudness) = ((more - PARTS + 1)..more).bsearch { loud?(it, loudness) }.to_i

    private def loud?(more, loudness) = heard(more) >= loudness - NEAR

    private def heard(more) = @loudness.call(gain(more))
  end

  private_constant :Search
end
