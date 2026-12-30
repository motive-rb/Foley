# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class TruePeak
    PIECE = 512
    MORE = Interpolation::SIZE - 1
    BEFORE = Array.new(Interpolation::REACH - 1, 0.0).freeze
    AFTER = Array.new(Interpolation::REACH, 0.0).freeze

    def self.pieces(levels, size, piece) = Array.new(size.ceildiv(piece)) { levels.drop(it * piece).first(piece + MORE) }

    def initialize(clip, rate)
      @clip = clip
      @levels = BEFORE + clip.levels + AFTER
      @interpolation = Interpolation.new(rate)
    end

    def within(span) = passages(span).sort_by { -it.limit }.reduce(loudest(span)) { |peak, passage| passage.lift(peak) }

    def highs(step) = passages(whole, Highs.piece(step)).flat_map { Highs.new(it, step).to_a }

    private def whole = Span.new(0, @clip.size)

    private def loudest(span) = Loudest.of(span.cut(@clip.levels, 0))

    private def passages(span, piece = PIECE) = TruePeak.pieces(span.cut(@levels, MORE), span.size, piece).map { Passage.new(it, @interpolation) }
  end

  private_constant :TruePeak
end
