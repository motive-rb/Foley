# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Sweep
    def initialize(filter, rate)
      @gains = Automation.new { filter.at(it).gains(rate) }
      @rate = rate
    end

    def response(input, memory)
      # A response is linear in the gains, so this is the response of the blended gains.
      # Working the gains out for each sample would take about three times as long.
      @gains.blend(memory.time(@rate)) { it.response(input, memory) }
    end
  end

  private_constant :Sweep
end
