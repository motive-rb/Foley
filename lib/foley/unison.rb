# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Unison
    def initialize(players)
      @players = players
      @root = Math.sqrt(players.size)
    end

    def next(time) = @players.sum { it.next(time) } / @root
  end

  private_constant :Unison
end
