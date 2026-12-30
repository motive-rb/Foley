# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Meter
    BLOCK = 0.4
    PER_SECOND = 10

    def self.of(clips, rate) = new(clips.map { Energy.new(Weighting.apply(it, rate)) }, rate)

    def initialize(energies, rate)
      @rate = rate
      @step = rate.fdiv(PER_SECOND)
      @size = (BLOCK * rate).round
      @energies = energies
    end

    def powers(span) = starts(span).map { power(it, [it + @size, span.last].min) }

    def loudness(span) = Gate.new(powers(span)).loudness

    def outline(step) = Outline.new(@energies.map { it.roots(step) }, @rate.fdiv(step))

    private def starts(span) = Array.new(blocks(span)) { span.first + (it * @step).round }

    private def blocks(span) = [span.size - @size, 0].max.div(@step) + 1

    private def power(first, last) = @energies.sum { it.between(first, last) } / @size
  end

  private_constant :Meter
end
