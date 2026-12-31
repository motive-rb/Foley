# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Fader < Measured.define(:gain, :pan)
    include Movable

    LAYOUTS = { 1 => :mono, 2 => :stereo }.freeze
    private_constant :LAYOUTS

    def initialize(gain: 1.0, pan: 0.0)
      super
      Setting.check(**settings)
    end

    def factors(channels) = public_send(LAYOUTS.fetch(channels))

    def mono = [gain] #: Array[Float]

    def stereo = [left, right]

    def left = side(-angle)

    def right = side(angle)

    def sides(take) = [factor(take, &:left), factor(take, &:right)]

    private def settings = { gain:, pan: }

    private def angle
      place = pan #: Float
      place * Math::PI / 4
    end

    private def side(angle)
      level = gain #: Float
      # The usual cosine and sine, times the root of 2, are 1.0000000000000002 in the middle.
      level * (Math.cos(angle) + Math.sin(angle))
    end
  end

  private_constant :Fader
end
