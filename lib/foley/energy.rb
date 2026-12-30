# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Energy
    def initialize(clip)
      sum = 0.0
      @totals = clip.levels.map { sum += it * it }.unshift(0.0)
    end

    def between(first, last) = before(last) - before(first)

    def root(first, size) = Math.sqrt(between(first, first + size) / size)

    def roots(step) = Array.new(@totals.size.pred.ceildiv(step)) { root(it * step, step) }

    private def before(index) = @totals.fetch([index, 0].max) { @totals.last }
  end

  private_constant :Energy
end
