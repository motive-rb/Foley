# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Mix
    def initialize(room, size)
      @room = room
      @sides = Sides.new(size)
      @sent = Channel.new(size)
    end

    def add(strip, clips)
      @sides.mix(clips, strip.gain)
      clips.each { @sent.add(it.levels, 0, strip.sent) } if @room
      self
    end

    def clips(take) = @sides.mix(echoes(take), 1.0).clips

    private def echoes(take)
      room = @room
      room ? room.apply(@sent.clip, take) : []
    end
  end
end
