# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Dips
    def initialize(dip, strikes, size)
      @gains = Array.new(size, 1.0)
      gains = dip.gains
      strikes.each { lay(gains, it - dip.fall) }
    end

    def call(level, index) = level * @gains.fetch(index)

    private def lay(gains, start) = gains.each.with_index(start) { |gain, index| lower(index, gain) }

    private def lower(index, gain) = (@gains[index] = [gain, @gains.fetch(index)].min if index.between?(0, @gains.size - 1))
  end
end
