# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Extent < Data.define(:size, :lead)
    def over(extent) = with(size: [size, extent.size].max, lead: lead || extent.lead)

    def delayed(samples) = with(size: samples + size, lead: led { samples + it })

    def backward = with(lead: led { size - 1 - it })

    def start(landing) = landing - lead.to_i

    private def led = lead && yield(lead)
  end

  private_constant :Extent
end
