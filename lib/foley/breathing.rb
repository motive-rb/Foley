# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Breathing
    BAND = Filter.new(:bandpass, 2000.0, 0.5)
    HELD = 0.01
    START = 0.15
    FALL = 0.04

    def self.share(since) = HELD + (START * Curve.fall(since, FALL))

    def initialize(noise, rendition, human)
      @noise = noise
      @loudness = Automation.new { human * rendition.strength(it) * Breathing.share(rendition.since(it)) }
    end

    def next(time) = @noise.next * @loudness.at(time)
  end

  private_constant :Breathing
end
