# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Highs
    def self.piece(step) = TruePeak::PIECE.div(step) * step

    def self.loudest(highs) = highs.max_by(&:size).to_a.each_index.map { |place| highest(highs, place) }

    def self.highest(highs, place) = Loudest.of(highs.map { it.fetch(place, 0.0) })
    private_class_method :highest

    def initialize(passage, step)
      @passage = passage
      @step = step
    end

    def to_a = [samples, *between].transpose.map { Loudest.of(it) }

    private def samples = stepped(@passage.samples)

    private def between = @passage.limit.zero? ? [] : @passage.rows.values.map { nearly(it) }

    private def nearly(row) = stepped(played(row)).map { @passage.most(it) }

    private def played(row) = row.numbers.first(@passage.size).drop(Crests::FIRST)

    private def stepped(levels) = levels.each_slice(@step).map { Loudest.of(it) }
  end

  private_constant :Highs
end
