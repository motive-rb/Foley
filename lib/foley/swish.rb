# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Swish < Measured.define(:band, :span, :curve, :length, but: [:band])
    include Instrument

    def initialize(**)
      super
      Filter.check(band:)
    end

    def sounding(take) = Swishing.new(self, take)

    def pitch(progress) = start(progress) + swept(progress)

    private def start(progress) = Setting.at(band.pitch, progress * length)

    private def swept(progress) = span * (progress ** curve)

    def self.swell(progress) = Math.sin(Math::PI * progress) ** 2
  end
end
