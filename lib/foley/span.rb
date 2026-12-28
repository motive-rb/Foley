# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Span < Data.define(:first, :last)
    def self.of(during, rate, size)
      check(during)
      first, last = times(during)
      new(sample(first * rate, size), sample(last * rate, size))
    end

    def self.heard(clip, rate, during) = of(during, rate, clip.size).cut(clip.levels, 0)

    def self.sample(place, size) = place.clamp(0, size).round

    def self.check(during) = (Range === during && times(during).all?(Numeric)) || raise(TypeError, "during takes a range of seconds, not #{during.inspect}")

    def self.times(during) = [during.begin || 0.0, during.end || Float::INFINITY]

    def initialize(first:, last:)
      last = [first, last].max
      super
    end

    def size = last - first

    def cut(levels, more) = levels[first, size + more] || []
  end

  private_constant :Span
end
