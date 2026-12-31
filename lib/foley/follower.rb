# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Follower < Measured.define(:clip, :over, :rate, :silent, :full, but: [:clip, :rate])
    def initialize(clip:, over:, rate:, silent: 0.0, full: 1.0)
      # Data's initialize freezes the value, so @rms can't be set after super.
      @rms = Rms.new(clip, over, rate)
      super
    end

    def at(time) = Automation.between(silent, full, @rms.at(time * rate))

    def between(silent, full)
      [silent, full].each { Numeric === it || raise(TypeError, "between takes two numbers, not #{it.inspect}") }
      with(silent:, full:)
    end
  end
end
