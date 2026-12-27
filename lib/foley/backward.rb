# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Backward < Data.define(:sound)
    include Sound

    def voice(take) = sound.voice(take).backward
  end
end
