# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Chain
    def self.start(filters, rate) = new(filters.map { it.start(rate) })

    def initialize(changes) = @changes = changes

    def call(level, index) = @changes.reduce(level) { |changed, change| change.call(changed, index) }
  end

  private_constant :Chain
end
