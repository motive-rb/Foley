# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Stretch < Data.define(:to, :from)
    def call(level, *) = level * to / from
  end

  private_constant :Stretch
end
