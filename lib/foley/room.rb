# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Room < Measured.define(:feedback, :damping, :spread, :tail, :level, but: [:spread])
    COMBS = [557, 593, 641, 683].freeze
    ALLPASSES = [225, 341].freeze

    def apply(clip, take)
      levels = padded(clip, take)
      [0, spread].map { Measured.as_is(clip.class, levels: answer(levels, it), lead: clip.lead) }
    end

    def kept = 1 - damping

    private def padded(clip, take) = clip.levels + Array.new(take.round(tail), 0.0)

    private def answer(levels, offset)
      side = Reverberator.new(self, offset)
      levels.map { side.call(it) * level }
    end
  end
end
