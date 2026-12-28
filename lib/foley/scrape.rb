# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Scrape < Measured.define(:band, :span, :every, :length, but: [:band, :every])
    include Instrument

    def initialize(**)
      super
      Filter.check(band:)
    end

    def sounding(take) = Scraping.new(self, take)

    def pitch(time) = Setting.at(band.pitch, time) + swept(time)

    def due?(index) = (index % every).zero?

    private def swept(time) = span * time / length

    def swell(time) = Math.sin(Math::PI * time / length)
  end
end
