# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Filter < Data.define(:kind, :pitch, :q)
    KINDS = { lowpass: :lowpass, highpass: :highpass, bandpass: :bandpass }.freeze
    private_constant :KINDS

    include Movable

    def self.check(**filters) = filters.each { |name, filter| self === filter || raise(TypeError, "#{name} takes a Foley::Filter, not #{filter.inspect}") }

    def initialize(**)
      super
      Setting.check(**settings)
    end

    def start(rate) = Biquad.new(self, rate)

    def apply(clip, take) = clip.map(start(take.rate))

    def tuning(rate) = moves? ? Sweep.new(self, rate) : gains(rate)

    def gains(rate) = Tuning.new(self, rate).gains(KINDS.fetch(kind))

    private def settings = { pitch:, q: }
  end
end
