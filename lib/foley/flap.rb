# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Flap < Data.define(:start, :length, :depth)
    def stop = start + length

    def over?(time) = time >= stop

    def left(time) = 1 - (depth * shut(time))

    private def shut(time) = Math.sin(Math::PI * share(time)) ** 2 #: Float

    private def share(time) = (time - start) / length
  end

  private_constant :Flap
end
