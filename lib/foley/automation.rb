# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Automation
    PER_SECOND = 200 # At 1000, a jump still clicks, and a setting that's slow to answer holds up the render.

    def initialize(&ask)
      @ask = ask
      @answers = {}
    end

    def at(time) = blend(time) { it }

    def blend(time)
      count, share = Automation.place(time)
      Automation.between(yield(answer(count)), yield(answer(count + 1)), share)
    end

    def near(time) = Automation.beside(Automation.nearest(time)).map { answer(it) }

    def nearest_to(time) = answer(Automation.nearest(time))

    def self.nearest(time) = (time * PER_SECOND).round

    def self.beside(count) = [count, count + 1, [count - 1, 0].max]

    def self.place(time) = (time * PER_SECOND).divmod(1)

    def self.between(from, to, share) = from + ((to - from) * share)

    private def answer(count) = @answers[count] ||= @ask.call(count.fdiv(PER_SECOND))
  end

  private_constant :Automation
end
