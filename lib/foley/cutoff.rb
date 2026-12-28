# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Cutoff
    QS = Array.new(4) { 0.5 / Math.sin(((2 * it) + 1) * Math::PI / 16) }.freeze

    def self.filters(kind, pitch) = QS.map { Filter.new(kind, pitch, it) }
  end

  private_constant :Cutoff
end
