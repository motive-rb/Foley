# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class StripRecording
    def initialize(strip, plays, take)
      @strip = strip
      @plays = plays
      @take = take
    end

    def clips(size, strikes) = dipped(filtered(played(size)), strikes)

    private def played(size) = @plays.reduce(Sides.new(size)) { |sides, play| play.record(@take, sides) }.clips

    private def filtered(clips)
      filter = @strip.filter
      filter ? clips.map { filter.apply(it, @take) } : clips
    end

    private def dipped(clips, strikes) = strikes.empty? ? clips : @strip.dip(@take).apply(clips, strikes.map { @take.round(it) })
  end

  private_constant :StripRecording
end
