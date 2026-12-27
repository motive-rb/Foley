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

    def clips = mixed.clips

    private def mixed = names.reduce(silence) { |sides, name| sides.mix(played(name), gain(name)) }

    private def names = @desk.strips.keys.sort

    private def gain(name) = @desk.strips.fetch(name).gain

    private def played(name) = @desk.on(name).reduce(silence) { |sides, play| play.record(@take, sides) }.clips

    private def silence = Sides.new(@size)
  end
end
