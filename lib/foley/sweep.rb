# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Sweep
    def initialize(filter, rate)
      # A response is a sum of the gains, each times something remembered, so the
      # blend of two responses is the response of the blended gains.
      @gains = Automation.new { filter.at(it).gains(rate) }
      @rate = rate
    end

    def response(input, memory) = @gains.blend(memory.time(@rate)) { it.response(input, memory) }
  end

  private_constant :Sweep
end
