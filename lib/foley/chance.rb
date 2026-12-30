# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Chance
    def self.check(human) = (Numeric === human && !human.negative?) || raise(ArgumentError, "human is a number, 0 or more, and not #{human.inspect}")

    attr_reader :human

    def initialize(human, random)
      @human = human
      @random = random
    end

    def place = @random.rand #: Float

    def lean(reach) = @human * reach * (Array.new(2) { place }.sum - 1) #: Float

    def near(number, share) = number * (1 + lean(share))

    def curved(share) = share ** (1 + @human) #: Float

    def wander(spread) = Wander.new(@human * spread, Array.new(Wander::COUNT) { wave(it) })

    private def wave(band) = [Wander.rate(band + place), place]
  end

  private_constant :Chance
end
