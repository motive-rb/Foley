# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Soundboard
    def initialize(body, rate) = @resonances = body.map { it.start(rate) }

    def call(level, *) = @resonances.sum(level) { it.call(level) }
  end

  private_constant :Soundboard
end
