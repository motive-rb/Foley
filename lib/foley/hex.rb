# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Hex
    DIGITS = 8

    def self.join(numbers) = numbers.pack("L<*").reverse.unpack1("H*").to_s.to_i(16)

    def self.split(whole, size) = unpacked(whole.to_s(16).rjust(DIGITS * size, "0"))

    def self.unpacked(digits) = [digits].pack("H*").reverse.unpack("l<*") #: Array[Integer]
    private_class_method :unpacked
  end

  private_constant :Hex
end
