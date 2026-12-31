# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "git_hook"

module Gate
  class Repository
    def initialize(root) = (@root = root)

    def committed? = !git("rev-list", "--all", "--max-count=1").empty?

    def shallow? = git("rev-parse", "--is-shallow-repository").chomp == "true"

    def released = git("tag", "--merged", "HEAD", "--list", "v*").split.map { it.delete_prefix("v") }

    def read(path) = File.binread(File.join(@root, path))

    def last_change(path, text)
      commit = git("log", "--max-count=1", "--format=%H", "-S#{text}", "--", path).chomp
      commit.empty? ? "" : git("show", "#{commit}:#{path}")
    end

    private def git(*arguments)
      output = IO.popen(GitHook::VARIABLES, ["git", *arguments], "rb", chdir: @root, &:read)
      $?.to_i.zero? ? output : raise("git #{arguments.first} failed")
    end
  end
end
