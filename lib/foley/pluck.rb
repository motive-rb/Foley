# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Pluck < Measured.define(:pitch, :overtone, :decay, :attack, :length, but: [:overtone])
    include Timed

    def level(time) = tone(time) * dying(time) * rising(time)

    private def tone(time) = Curve.sine(pitch, time) + overtone.overtone(pitch, time)

    private def dying(time) = Curve.decay(time, decay)

    private def rising(time) = Curve.rise(time, attack)
  end
end
