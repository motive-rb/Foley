# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "rbs"

module Gate
  class Signature < Data.define(:path)
    def constants = tables.flat_map(&:keys).map { it.to_s.delete_prefix("::") }

    # Interfaces and type aliases aren't constants, so Ruby has nothing to hide.
    private def tables = environment.then { [it.class_decls, it.class_alias_decls, it.constant_decls] }

    private def environment
      loader = RBS::EnvironmentLoader.new(core_root: nil)
      loader.add(path: Pathname(path))
      RBS::Environment.from_loader(loader)
    end
  end
end
