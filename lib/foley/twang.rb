# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Twang < Measured.define(:pitch, :bright, :place, :ring, :body, :length, but: [:body])
    include Instrument

    def initialize(body: [], **) = super

    def voice(take) = super.map(Soundboard.new(body, take.rate))

    def sounding(take) = Twanging.new(self, take)

    def harmonics(rate) = Harmonics.new(self, Harmonics.below(rate / 2.0, pitch))

    def turns(time) = pitch * time

    def left(time) = Curve.fall(time, ring)
  end
end
