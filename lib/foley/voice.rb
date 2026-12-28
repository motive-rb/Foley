# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Voice < Data.define(:size, :level, :lead)
    def initialize(size:, level:, lead: nil) = super

    def extent = Extent.new(size:, lead:)

    def levels(limit = size) = Array.new(size.clamp(0, limit)) { level.call(it) * 1.0 }

    def clip = Measured.as_is(Clip, levels:, lead:)

    def at(index) = index.between?(0, size - 1) ? level.call(index) * 1.0 : 0.0

    def over(voice) = reaching(extent.over(voice.extent)) { at(it) + voice.at(it) }

    def delayed(samples) = reaching(extent.delayed(samples)) { at(it - samples) }

    def backward
      reversed = levels.reverse
      reaching(extent.backward) { reversed.fetch(it) }
    end

    def map(change) = with(level: Changed.new(level, change))

    def scaled(factor) = map(Stretch.by(factor))

    private def reaching(extent, &level) = with(level:, **extent.to_h)
  end
end
