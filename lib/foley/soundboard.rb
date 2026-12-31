# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Soundboard
    def initialize(body, rate) = @resonances = body.map { it.start(rate) }

    def call(level, *)
      # With sum(level), the first resonance would hear each sample twice: in Ruby
      # 4.0.6 to 4.0.10, Array#sum calls its block twice for the first element when
      # it starts at a Float (https://github.com/ruby/ruby/pull/19022).
      level + @resonances.sum { it.call(level) } #: Float
    end
  end

  private_constant :Soundboard
end
