# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Sides
    def initialize(size) = @channels = Array.new(2) { Channel.new(size) }

    def add(voice, at, factors)
      levels = voice.levels(@channels.first.room(at))
      @channels.each_with_index { |channel, index| channel.add(levels, at, factors.fetch(index)) }
      self
    end

    def mix(clips, gain)
      clips.each_with_index { |clip, index| @channels.fetch(index).add(clip.levels, 0, gain) }
      self
    end

    def clips = @channels.map(&:clip)
  end

  private_constant :Sides
end
