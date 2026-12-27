# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Fader < Data.define(:gain, :pan)
    LAYOUTS = { 1 => :mono, 2 => :stereo }.freeze

    def initialize(gain: 1.0, pan: 0.0) = super

    def factors(channels) = public_send(LAYOUTS.fetch(channels))

    def mono = [gain]

    def stereo = [side(-angle), side(angle)]

    private def angle = pan * Math::PI / 4

    private def side(angle) = gain * (Math.cos(angle) + Math.sin(angle))
  end
end
