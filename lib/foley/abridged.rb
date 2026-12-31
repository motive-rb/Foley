# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Abridged
    def inspect = "#<data #{self.class} #{size} #{(size == 1) ? 'sample' : 'samples'}, lead=#{lead.inspect}>"

    alias to_s inspect

    def pretty_print(printer) = printer.text(inspect)
  end

  private_constant :Abridged
end
