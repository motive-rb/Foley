# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Gate
  class Signatures < Data.define(:root, :folder)
    def hidden? = File.directory?(File.join(root, internal))

    def public_files = files.reject { it.start_with?("#{internal}/") }.sort

    private def files = Dir.glob("#{folder}/**/*.rbs", base: root)

    private def internal = "#{folder}/_internal"
  end
end
