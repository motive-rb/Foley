# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Voice < Data.define(:size, :level)
    def levels(limit = size) = Array.new(size.clamp(0, limit)) { level.call(it) }

    def at(index) = index.between?(0, size - 1) ? level.call(index) : 0.0

    def over(voice) = with(size: longer(voice), level: -> (index) { at(index) + voice.at(index) })

    def delayed(samples) = with(size: samples + size, level: -> (index) { at(index - samples) })

    def map(change) = with(level: -> (index) { change.call(level.call(index), index) })

    def scaled(factor) = map(factor.is_a?(Ride) ? factor : Stretch.new(factor, 1.0))

    private def longer(voice) = [size, voice.size].max
  end
end
