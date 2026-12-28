# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Biquad
    def initialize(filter, rate, gains = filter.tuning(rate))
      @filter = filter
      @gains = gains
      @memory = Memory.new
    end

    def retune(pitch, rate) = @gains = @filter.with(pitch:, q: Setting.at(@filter.q, @memory.time(rate))).gains(rate)

    def call(input, *) = @memory.keep(input, @gains.response(input, @memory))
  end
end
