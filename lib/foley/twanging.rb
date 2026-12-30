# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Twanging
    def initialize(twang, take)
      @twang = twang
      @take = take
      @harmonics = twang.harmonics(take.rate)
      @finger = Finger.new(twang, take)
    end

    def call(index)
      time = @take.time(index)
      vibration(time) + @finger.scrape(time)
    end

    private def vibration(time) = @harmonics.level(@twang.turns(time), @twang.left(time))
  end

  private_constant :Twanging
end
