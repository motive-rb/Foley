# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Layers < Data.define(:sound, :under)
    include Sound

    def initialize(sound:, under:)
      super
      Sound.check(sound, under)
    end

    def voice(take) = Ensemble.new([sound, under].map { it.voice(take) }).voice
  end

  private_constant :Layers
end
