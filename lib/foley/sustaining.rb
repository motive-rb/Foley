# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Sustaining
    def initialize(note, take)
      @note = note
      @take = take
      @held = note.held(take)
    end

    def call(index)
      time = @take.time(index)
      @note.shape(@held.next(time), time)
    end
  end

  private_constant :Sustaining
end
