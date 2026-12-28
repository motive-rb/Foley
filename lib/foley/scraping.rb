# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Scraping
    def initialize(scrape, take)
      @scrape = scrape.with(band: scrape.band.smooth)
      @take = take
      @noise = ColoredNoise.white(scrape, take, @scrape.band)
    end

    def call(index)
      time = @take.time(index)
      retune(time) if @scrape.due?(index)
      @noise.next * @scrape.swell(time)
    end

    private def retune(time) = @noise.retune(@scrape.pitch(time), @take.rate)
  end

  private_constant :Scraping
end
