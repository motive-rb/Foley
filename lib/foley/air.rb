# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Air < Data.define(:length)
    include Noisy

    def level(_time, drawn) = drawn

    def source = WhiteNoise
  end
end
