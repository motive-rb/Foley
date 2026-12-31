# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Solo
    def initialize(desk, names)
      @desk = desk
      @names = names
    end

    def desk = @desk.with(strips:, plays: @desk.on(*@names), unheard:)

    private def strips = @names.to_h { [it, @desk.strips.fetch(it)] }

    private def unheard
      # The times and not the plays, so that a strip alone is equal in two mixes in which
      # only the other strips sound different.
      missing.to_h { [it, @desk.strikes(it)] }
    end

    private def missing = (sidechains - @names).select { @desk.strip?(it) }

    private def sidechains = strips.values.filter_map(&:under)
  end

  private_constant :Solo
end
