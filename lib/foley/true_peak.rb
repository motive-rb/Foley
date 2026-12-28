# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class TruePeak
    PIECE = Interpolation::REACH
    SILENCE = Array.new(PIECE, 0.0).freeze

    def initialize(clip, rate)
      @levels = SILENCE + clip.levels + SILENCE
      @interpolation = Interpolation.new(rate)
    end

    def within(span) = passages(span).sort_by { -it.limit }.reduce(0.0) { |peak, passage| passage.lift(peak) }

    private def passages(span) = pieces(span).each_cons(3).map { Passage.new(it.flatten, @interpolation) }

    private def pieces(span) = span.cut(@levels, 2 * PIECE).each_slice(PIECE)
  end

  private_constant :TruePeak
end
