# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Dips
    def initialize(dip, strikes, size)
      @nearness = Array.new(size, 0.0)
      nearness = dip.nearness
      strikes.each { lay(nearness, it - dip.fall) }
      @loss = dip.loss(@nearness)
    end

    def call(level, index) = level * (1 - @loss.fetch(index))

    private def lay(nearness, start) = nearness.each.with_index(start) { |near, index| approach(index, near) }

    private def approach(index, near) = (@nearness[index] = [near, @nearness.fetch(index)].max if index.between?(0, @nearness.size - 1))
  end

  private_constant :Dips
end
