# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Recording
    def initialize(desk, take)
      @desk = desk
      @take = take
      @size = take.round(desk.seconds)
    end

    def clips = mixed.clips(@take)

    private def mixed = strips.reduce(silence) { |mix, (name, strip)| mix.add(strip, shaped(name, strip)) }

    private def silence = Mix.new(@desk.room, @size)

    private def strips = @desk.strips.sort_by(&:first)

    private def shaped(name, strip) = played(name).map { strip.shape(it, @take) }

    private def played(name) = @desk.on(name).reduce(Sides.new(@size)) { |sides, play| play.record(@take, sides) }.clips
  end
end
