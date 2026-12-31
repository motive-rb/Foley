# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "changelog"
require_relative "repository"

module Gate
  class DatedSections
    SHALLOW = "#{Changelog::PATH} can't be checked in a shallow clone: fetch the whole history".freeze

    def initialize(root) = (@repository = Repository.new(root))

    def problems
      return [] unless @repository.committed?

      @repository.shallow? ? [SHALLOW] : changed + removed
    end

    private def changed = altered.map { "#{Changelog::PATH} changes the section of #{it}, which was dated: put the change under Unreleased" }

    private def altered = current.versions.reject { kept?(it) }

    private def removed = (@repository.released - current.versions).map { "#{Changelog::PATH} has no dated section for #{it}, which is tagged" }

    private def current = @current ||= Changelog.new(@repository.read(Changelog::PATH))

    private def kept?(version) = current.keeps?(as_dated(version), version)

    # A section that was never committed, or that the newest commit to add or
    # remove its heading took out, has no earlier text to keep.
    private def as_dated(version) = Changelog.new(@repository.last_change(Changelog::PATH, Changelog.heading(version)))
  end
end
