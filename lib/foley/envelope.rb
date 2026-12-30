# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Envelope
    def initialize(gains, step)
      @gains = gains
      @step = step
    end

    def means = @gains.each_cons(2).map { it.sum / 2 }

    def call(level, index)
      place, more = index.divmod(@step)
      level * between(place, more.fdiv(@step))
    end

    private def between(place, share) = Automation.between(@gains.fetch(place), @gains.fetch(place + 1), share)
  end

  private_constant :Envelope
end
