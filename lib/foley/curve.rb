# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Curve
    TURN = 2 * Math::PI

    def self.sine(pitch, time, multiple = 1.0) = Math.sin(multiple * TURN * pitch * time)

    def self.rise(time, attack) = (time < attack) ? time * 1.0 / attack : 1.0

    def self.decay(time, rate) = (rate == Float::INFINITY) ? 0.0 : Math.exp(-time * 1.0 * rate)

    def self.fall(time, tau) = tau.zero? ? 0.0 : Math.exp(-time * 1.0 / tau)

    def self.release(time, length, over) = [((length * 1.0) - time) / over, 1.0].min
  end
end
