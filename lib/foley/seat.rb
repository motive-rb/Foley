# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Seat < Data.define(:tuning, :phase, :late, :early)
    def held(rendition, rate) = Held.new(Automation.new { rendition.note(it) }, rate / tuning, phase)
  end

  private_constant :Seat
end
