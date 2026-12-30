# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Crests
    FIRST = Interpolation::SIZE - 1

    def self.both(passage, place, near) = [near, -near].map { new(passage, place, it) }

    def initialize(passage, place, near)
      @passage = passage
      @place = place
      @near = near
    end

    def lift(peak)
      lane = @passage.size
      peak = [peak, @passage.level(@place, lane)].max while (lane = last(peak, lane)) >= FIRST
      peak
    end

    private def last(peak, before) = @near.last_above(@passage.least(peak), before)
  end

  private_constant :Crests
end
