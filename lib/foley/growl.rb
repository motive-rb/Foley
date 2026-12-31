# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Growl
    def initialize(throat, take)
      @throat = throat
      @take = take
      @flap = throat.flap(0.0)
    end

    def call(level, index) = level * left(@take.time(index))

    private def left(time)
      @flap = @throat.flap(@flap.stop) if @flap.over?(time)
      @flap.left(time)
    end
  end

  private_constant :Growl
end
