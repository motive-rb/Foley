# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Player
    def initialize(rendition, held, breathing)
      @rendition = rendition
      @held = held
      @breathing = breathing
    end

    def next(time) = (@held.next(time) + @breathing.next(time)) * @rendition.level(time)
  end

  private_constant :Player
end
