# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Limiter
    WIDTH = 8

    def self.averages(gains) = gains.each_cons(WIDTH).map { it.sum / WIDTH }

    def self.padded(gains, size) = [*gains.first(1) * size, *gains, *gains.last(1) * size]

    def initialize(highs, ceiling) = @most = highs.map { ceiling / it }

    def gains(gain) = Limiter.averages(Limiter.averages(Limiter.padded(least(gain), WIDTH - 1)))

    private def least(gain) = needed(gain).each_cons(2 * WIDTH).map { it.min.to_f }

    private def needed(gain) = Limiter.padded(@most.map { [it, gain].min }, WIDTH)
  end

  private_constant :Limiter
end
