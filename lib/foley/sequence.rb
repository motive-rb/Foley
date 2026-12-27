# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Sequence < Data.define(:first, :second)
    include Sound

    def voice(take)
      before = first.voice(take)
      before.over(second.voice(take).delayed(before.size))
    end
  end
end
