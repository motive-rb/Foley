# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Channel
    def self.heard(levels, at) = levels.drop([-at, 0].max)

    def initialize(size) = @levels = Array.new(size, 0.0)

    def size = @levels.size

    def room(at) = [size - at, 0].max

    def add(levels, at, factor)
      # Most factors are numbers, and mixing applies one without a second pass over the levels.
      return add(factor.apply(levels), at, 1.0) if factor.is_a?(Ride)

      mix(Channel.heard(levels, at), [at, 0].max, factor)
      self
    end

    private def mix(levels, start, factor) = levels.first(room(start)).each.with_index(start) { |level, index| @levels[index] += level * factor }

    def clip(lead = nil) = Measured.as_is(Clip, levels: @levels.dup, lead:)
  end

  private_constant :Channel
end
