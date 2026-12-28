# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Desk < Measured.define(:seconds, :room, :stop, :strips, :plays, :unheard, but: [:room, :strips, :plays, :unheard])
    EMPTY = {
      strips: {}, #: Hash[Symbol, Strip]
      plays: [], #: Array[Play]
      unheard: {}, #: Hash[Symbol, Array[Float]]
    }.freeze
    private_constant :EMPTY

    def initialize(seconds:, room: nil, stop: nil, **contents)
      contents = EMPTY.merge(contents).transform_values { it.dup.freeze }
      super
    end

    def strip(name, **settings) = with(strips: strips.merge(name => named(name).with(**settings)))

    def play(name, sound, **placement) = strip(name).with(plays: [*plays, Play.new(strip: name, sound:, **placement)])

    def only(*names) = Solo.new(self, names).desk

    def on(*names) = plays.select { names.include?(it.strip) }

    def strip?(name) = [strips, unheard].any? { it.key?(name) }

    def strikes(name) = [*unheard[name], *times(name)].sort.freeze

    def ending = [seconds, *stop].min #: Float

    def record(take) = Recording.new(self, take).clips

    private def times(name) = on(name).map(&:at)

    private def named(name) = strips.fetch(name) { Strip.new }
  end
end
