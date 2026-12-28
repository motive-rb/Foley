# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Mix
    def initialize(room, take, size)
      @room = room
      @take = take
      @sides = Sides.new(size)
      @sent = Channel.new(size)
    end

    def add(strip, clips)
      @sides.mix(clips, strip.factor(@take, &:gain))
      share(clips, strip.factor(@take, &:sent)) if @room
      self
    end

    def clips = @sides.mix(echoes, 1.0).clips

    private def share(clips, sent) = clips.each { @sent.add(it.levels, 0, sent) }

    private def echoes
      room = @room
      room ? room.apply(@sent.clip, @take) : []
    end
  end

  private_constant :Mix
end
