# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Blowing
    def initialize(horn, take)
      @horn = horn
      @take = take
      @held = horn.held(take)
    end

    def call(index)
      time = @take.time(index)
      @horn.shape(@held.next(time), time)
    end
  end

  private_constant :Blowing
end
