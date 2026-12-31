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

    private def vibration(time)
      # A loop of delayed samples with a filter in it (Karplus-Strong) can't ring for long
      # at a high pitch. The filter takes too much each time round, and a gain that makes
      # up for it makes the low end of the loop grow without limit.
      @harmonics.level(@twang.turns(time), @twang.left(time))
    end
  end

  private_constant :Twanging
end
