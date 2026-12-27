# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Layers < Data.define(:sound, :under)
    include Sound

    def voice(take) = sound.voice(take).over(under.voice(take))
  end
end
