# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Instrument
    include Sound

    def voice(take) = Voice.new(size: take.round(length), level: sounding(take))
  end

  private_constant :Instrument
end
