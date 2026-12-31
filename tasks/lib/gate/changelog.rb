# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Gate
  class Changelog
    PATH = "CHANGELOG.md"

    def self.heading(version) = "## [#{version}] - "

    def initialize(text) = (@text = text)

    def versions = @text.scan(/^## \[([^\]\n]+)\] - /).flatten

    def section(version) = @text[/^#{Regexp.escape(Changelog.heading(version))}.*?(?=^## |^\[[^\]\n]+\]: |\z)/m]&.rstrip

    def keeps?(earlier, version) = [nil, section(version)].include?(earlier.section(version))
  end
end
