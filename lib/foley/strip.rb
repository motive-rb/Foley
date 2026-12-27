# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Strip < Data.define(:gain, :share)
    def initialize(gain: 1.0, share: 1.0) = super

    def sent = gain * share / 2.0
  end
end
