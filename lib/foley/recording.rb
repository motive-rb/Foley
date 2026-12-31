# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Recording
    def initialize(desk, take)
      @desk = desk
      @take = take
      @size = take.round(desk.ending)
      @strikes = desk.strips.to_h { |name, strip| [name, Sidechain.new(name, strip, desk).strikes] }
    end

    def clips = mixed.clips.map { it.with(levels: it.levels + rest) }

    private def mixed = strips.reduce(silence) { |mix, (name, strip)| mix.add(strip, recorded(name, strip)) }

    private def rest = Array.new(@take.round(@desk.seconds) - @size, 0.0)

    private def silence = Mix.new(@desk.room, @take, @size)

    private def strips
      # By name, since a sum of Floats depends on its order, and equal desks have to record the same.
      @desk.strips.transform_values(&:smooth).sort_by(&:first)
    end

    private def recorded(name, strip) = StripRecording.new(strip, @desk.on(name), @take).clips(@size, @strikes.fetch(name))
  end

  private_constant :Recording
end
