# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Strip < Measured.define(:gain, :filter, :share, :dips, :under, :recovery, but: [:filter, :under])
    include Movable

    UNTOUCHED = { gain: 1.0, filter: nil, share: 1.0, dips: 0.0, under: nil, recovery: 0.25 }.freeze
    FALL = 0.005 # In no time, the fall would click. Begun at the strike, it would leave the strike's start covered.
    private_constant :UNTOUCHED, :FALL

    def initialize(**settings)
      settings = UNTOUCHED.merge(settings)
      super
      Setting.check(**self.settings)
      Filter.check(**{ filter: }.compact)
    end

    def at(time) = super.with(filter: filter&.at(time))

    def smooth = super.with(filter: filter&.smooth)

    def dips?
      depth = dips #: Float
      Setting.moves?(depth) || !depth.zero?
    end

    def strikes(desk)
      # When the other strip's plays land, and not how loud they are, as a compressor
      # would. Then turning the kick down, or leaving it out, doesn't change the bass.
      under ? desk.strikes(under) : []
    end

    def dip(take) = Dip.new(factor(take, &:dips), take.round(FALL), take.round(recovery))

    def sent
      level = gain #: Float
      portion = share #: Float
      level * portion / 2.0
    end

    private def settings = { gain:, share:, dips: }
  end
end
