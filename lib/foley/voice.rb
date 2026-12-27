# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Voice < Data.define(:size, :level, :lead)
    def initialize(size:, level:, lead: nil) = super

    def extent = Extent.new(size:, lead:)

    def levels(limit = size) = Array.new(size.clamp(0, limit)) { level.call(it) }

    def clip = Clip.new(levels:, lead:)

    def at(index) = index.between?(0, size - 1) ? level.call(index) : 0.0

    def over(voice) = reaching(extent.over(voice.extent)) { at(it) + voice.at(it) }

    def delayed(samples) = reaching(extent.delayed(samples)) { at(it - samples) }

    def backward
      reversed = levels.reverse
      reaching(extent.backward) { reversed.fetch(it) }
    end

    def map(change) = with(level: -> (index) { change.call(level.call(index), index) })

    def scaled(factor) = map(factor.is_a?(Ride) ? factor : Stretch.new(factor, 1.0))

    private def reaching(extent, &level) = with(level:, **extent.to_h)
  end
end
