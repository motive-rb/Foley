# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Press
    PER_SECOND = 1000.0
    SIZES = (8..TruePeak::PIECE)
    ROOM = 0.01

    def initialize(level, peak)
      @level = level
      @peak = peak
      @step = (level.rate / PER_SECOND).round.clamp(SIZES)
      @loudness = {}
    end

    def loudness(gain) = @loudness[gain] ||= outline.loudness(envelope(gain).means)

    def level(gain)
      envelope = envelope(gain)
      Level.of(@level.clips.map { it.map(envelope) }, rate: @level.rate)
    end

    def under?(level) = level.peak <= @peak

    private def envelope(gain) = Envelope.new(gains(gain, Decibels.exact(gain)), @step)

    private def gains(gain, factor) = (gain > room) ? limiter.gains(factor) : [factor] * points

    private def points = @level.size.ceildiv(@step) + 1

    private def room = @room ||= @peak - @level.peak

    private def outline = @outline ||= @level.meter.outline(@step)

    private def limiter = @limiter ||= Limiter.new(@level.highs(@step), Decibels.exact(@peak - ROOM))
  end

  private_constant :Press
end
