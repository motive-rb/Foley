# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Weighting < Data.define(:filter, :parts)
    HEAD = new(Filter.new(:lowpass, 1681.9744509555298, 0.7071752369554183), { lowpass: 1.0, bandpass: 1.2587209302325613, highpass: 1.5848647011308554 }.freeze)
    LOWS = new(Filter.new(:highpass, 38.13547087606642, 0.5003270373244305), { highpass: 1.0049948987146884 }.freeze)

    HIGHEST = 24_000.0

    def self.apply(clip, rate) = clip.map(Chain.start(filters(rate), rate))

    def self.filters(rate) = ceiling(rate) + [HEAD, LOWS]

    def self.ceiling(rate) = (rate > 2 * HIGHEST) ? Cutoff.filters(:lowpass, HIGHEST) : []

    def start(rate) = Biquad.new(filter, rate, gains(rate))

    def gains(rate)
      # ITU-R BS.1770 has tables of gains for 48 and 96 kHz alone. HEAD and LOWS are the
      # settings that its gains for 48 kHz come from, so they give the gains at any rate.
      shares(rate).reduce { |all, gains| all.over(gains) }
    end

    private def shares(rate) = parts.map { |kind, part| filter.with(kind:).gains(rate).scaled(part) }
  end

  private_constant :Weighting
end
