# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Filter < Measured.define(:kind, :pitch, :q, but: [:kind])
    KINDS = %i[lowpass highpass bandpass].freeze
    private_constant :KINDS

    include Movable

    def self.check(**filters) = filters.each { |name, filter| self === filter || raise(TypeError, "#{name} takes a Foley::Filter, not #{filter.inspect}") }

    def initialize(**)
      super
      Choice.check("a filter", kind, KINDS)
      Setting.check(**settings)
    end

    def start(rate) = Biquad.new(self, rate)

    def apply(clip, take) = clip.map(start(take.rate))

    def tuning(rate) = moves? ? Sweep.new(self, rate) : gains(rate)

    def gains(rate) = Tuning.new(self, rate).gains(kind)

    private def settings = { pitch:, q: }
  end
end
