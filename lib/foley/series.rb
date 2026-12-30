# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Series
    def initialize(turns, ratio)
      # A whole turn changes nothing, and the angle of thousands is less exact.
      @angle = Curve::TURN * (turns % 1)
      @ratio = ratio
    end

    def sum(count) = (past(0) - past(count)) / spread

    private def past(count) = (@ratio ** count) * step(count)

    private def step(count) = cosine(count + 1) - (@ratio * cosine(count))

    private def spread = 1 + (@ratio * (@ratio - doubled))

    private def doubled = cosine(1) * 2

    private def cosine(multiple) = Math.cos(multiple * @angle)
  end

  private_constant :Series
end
