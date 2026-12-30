# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Rms
    def self.check(over)
      Take.check(over:)
      raise ArgumentError, "over takes a stretch longer than 0 seconds, and not an infinite one, not #{over}" unless over.positive? && over.finite?
    end

    def initialize(clip, over, rate)
      Rms.check(over)
      @clip = clip
      @width = [(over * rate).round, 1].max
    end

    def at(place) = has?(place) ? [root(first(place)), 1.0].min : 0.0

    private def has?(place) = (0...(@clip.size)).cover?(place)

    private def first(middle) = (middle - (@width / 2.0)).round

    private def root(first) = Math.sqrt(energy.between(first, first + @width) / @width)

    private def energy = @energy ||= Energy.new(@clip)
  end

  private_constant :Rms
end
