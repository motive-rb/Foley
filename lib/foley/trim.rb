# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Trim
    def initialize(loudest, peak)
      loudest && peak && raise(ArgumentError, "loudest and peak each decide how loud the file is, so give one of them")
      peak && Amount.check("decibels", peak:)
      @loudest = loudest
      @peak = peak
    end

    def gain(clips, rate) = to_peak { Level.of(clips, rate:).peak } || to_loudest(clips) || 1.0

    private def to_peak = @peak&.then { Decibels.gain(it, Decibels.factor(yield)) }

    private def to_loudest(clips) = @loudest&.then { Decibels.gain(it, Loudest.of(clips.map(&:loudest))) }
  end

  private_constant :Trim
end
