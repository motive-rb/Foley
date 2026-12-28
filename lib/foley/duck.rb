# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Duck
    def self.answers?(object, name) = Kernel.instance_method(:respond_to?).bind_call(object, name)

    def self.shown(object) = answers?(object, :inspect) ? object.inspect : Kernel.instance_method(:inspect).bind_call(object)
  end
end
