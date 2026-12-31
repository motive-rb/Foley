# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Level
    def self.of(clips, rate:) = new(clips, rate)

    attr_reader :clips, :rate

    def initialize(clips, rate)
      @clips = clips
      @rate = rate
    end

    def loudness(during: 0.0..) = meter.loudness(span(during))

    def peak(during: 0.0..) = Decibels.of(highest(span(during)))

    def above(pitch) = Level.new(@clips.map { it.map(Chain.start(Cutoff.filters(:highpass, pitch), @rate)) }, @rate)

    def reaching(loudness, peak:)
      Loudening.check(loudness, peak)
      Loudening.new(self, loudness, peak).clips
    end

    def size = @clips.map(&:size).max.to_i

    def inspect = "#<#{self.class} clips=#{@clips.inspect}, rate=#{@rate.inspect}>"

    def highs(step) = Highs.loudest(peaks.map { it.highs(step) })

    def meter = @meter ||= Meter.of(@clips, @rate)

    private def highest(span) = peaks.map { it.within(span) }.max.to_f

    private def peaks = @peaks ||= @clips.uniq.map { TruePeak.new(it, @rate) }

    private def span(during) = Span.of(during, @rate, size)
  end
end
