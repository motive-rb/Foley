# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Channel
    def initialize(size) = @levels = Array.new(size, 0.0)

    def size = @levels.size

    def room(at) = [size - at, 0].max

    def add(levels, at, factor)
      mix(levels.drop([-at, 0].max), [at, 0].max, factor)
      self
    end

    private def mix(levels, start, factor) = levels.first(room(start)).each.with_index(start) { |level, index| @levels[index] += level * factor }

    def clip = Clip.new(@levels.dup)
  end
end
