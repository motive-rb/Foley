# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Tries
    MOST = 4
    NEAR = 0.1 # As far off as EBU Tech 3341 lets a meter be.

    def initialize(press, start, loudness)
      @press = press
      @start = start
      @loudness = loudness
      @heard = []
    end

    def found(aim = @loudness) = pressed(aim)&.then { met?(it) ? it : again(aim, it.loudness) }

    def nearest = [*@heard, loudest].min_by { away(it) }.to_f

    private def loudest = @press.level(search(@loudness).loudest).loudness

    private def pressed(aim) = (@heard.size < MOST) ? search(aim).least(aim)&.then { @press.level(it) } : nil

    private def again(aim, loudness)
      @heard << loudness
      found(aim + @loudness - loudness)
    end

    private def search(aim) = Search.new(aim - @start) { @press.loudness(it) }

    private def met?(level) = away(level.loudness) <= NEAR && @press.under?(level)

    private def away(loudness) = (loudness - @loudness).abs
  end

  private_constant :Tries
end
