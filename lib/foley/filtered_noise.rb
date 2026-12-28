# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class FilteredNoise
    def initialize(sound, take)
      @sound = sound
      @take = take
      @noise = ColoredNoise.white(sound, take, sound.filter)
    end

    def call(index) = @sound.shape(@noise.next, @take.time(index))
  end

  private_constant :FilteredNoise
end
