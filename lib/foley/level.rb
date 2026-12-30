# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Level
    def self.of(clips, rate:) = new(clips, rate)

    def initialize(clips, rate)
      @clips = clips
      @rate = rate
    end

    def loudness(during: 0.0..) = Gate.new(meter.powers(span(during))).loudness

    def peak(during: 0.0..) = 20 * Math.log10(highest(span(during)))

    def above(pitch) = Level.new(@clips.map { it.map(Chain.start(Cutoff.filters(:highpass, pitch), @rate)) }, @rate)

    private def highest(span) = peaks.map { it.within(span) }.max.to_f

    private def peaks = @peaks ||= @clips.uniq.map { TruePeak.new(it, @rate) }

    private def meter = @meter ||= Meter.new(@clips, @rate)

    private def span(during) = Span.of(during, @rate, @clips.map(&:size).max.to_i)
  end
end
