# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Desk < Data.define(:seconds, :room, :strips, :plays)
    def initialize(seconds:, room: nil, strips: {}, plays: [])
      strips = strips.dup.freeze
      plays = plays.dup.freeze
      super
    end

    def strip(name, **settings) = with(strips: strips.merge(name => named(name).with(**settings)))

    def play(name, sound, **placement) = strip(name).with(plays: [*plays, Play.new(strip: name, sound:, **placement)])

    def only(*names) = with(strips: names.to_h { [it, strips.fetch(it)] }, plays: on(*names))

    def on(*names) = plays.select { names.include?(it.strip) }

    def record(take) = Recording.new(self, take).clips

    private def named(name) = strips.fetch(name) { Strip.new }
  end
end
