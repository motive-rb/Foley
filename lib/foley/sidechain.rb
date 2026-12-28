# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Sidechain
    def initialize(name, strip, desk)
      @name = name.inspect
      @strip = strip
      @desk = desk
    end

    def strikes
      under = @strip.under
      under ? check_strip(under) : check_dips
      @strip.strikes(@desk)
    end

    private def check_dips = @strip.dips? && raise(ArgumentError, "strip #{@name} has dips: but no under:, the name of the strip that it dips under")

    # From the receiver and the key, Ruby suggests the name that was meant.
    private def check_strip(under) = @desk.strip?(under) || raise(KeyError.new("strip #{@name} dips under #{under.inspect}, a strip that the desk doesn't have", receiver: @desk.strips, key: under))
  end

  private_constant :Sidechain
end
