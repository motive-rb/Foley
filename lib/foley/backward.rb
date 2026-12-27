# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Backward < Data.define(:sound)
    include Sound

    def voice(take) = Clip.new(sound.voice(take).levels.reverse).voice
  end
end
