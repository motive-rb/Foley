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

    private def meter = @meter ||= Meter.new(@clips, @rate)

    private def span(during) = Span.of(during, @rate, @clips.map(&:size).max.to_i)
  end
end
