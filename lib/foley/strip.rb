# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Strip < Data.define(:gain, :filter, :share)
    def initialize(gain: 1.0, filter: nil, share: 1.0) = super

    def shape(clip, take) = filter ? filter.apply(clip, take) : clip

    def sent = gain * share / 2.0
  end
end
