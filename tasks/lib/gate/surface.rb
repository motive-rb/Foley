# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "signature"

module Gate
  class Surface < Data.define(:namespace, :files)
    def faults = exposed + unshown

    private def exposed = declared.except(*callable).map { |name, path| "#{path}: #{name} is private, so its signature belongs under sig/_internal/" }

    private def unshown
      missing = callable - declared.keys
      missing.map { "#{it} is public, and no signature outside sig/_internal/ declares it" }
    end

    # Each constant of the namespace that a file declares, with that file.
    private def declared = files.flat_map { |path| names_in(path).map { [it, path] } }.to_h

    private def names_in(path) = Signature.new(path:).constants.grep(/\A#{namespace}::/)

    private def callable = under(namespace)

    private def under(owner) = owner.constants(false).flat_map { reached("#{owner}::#{it}", owner.const_get(it)) }

    private def reached(name, value) = (Module === value) ? [name, *under(value)] : [name]
  end
end
