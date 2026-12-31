# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require "tmpdir"
require "gate/dated_sections"

class DatedSectionsTest < Minitest::Test
  FIRST = "## [0.1.0] - 2026-01-01\n\n- A bell.\n"
  SECOND = "## [0.2.0] - 2026-02-01\n\n- A horn.\n"

  def test_passes_a_new_section_above_the_dated_ones = in_repository do |root|
    write(root, "- A drum.\n", SECOND, FIRST)

    assert_empty problems(root)
  end

  def test_passes_an_entry_under_unreleased = in_repository do |root|
    commit(root, "- A drum.\n", FIRST)

    assert_empty problems(root)
  end

  def test_fails_an_edit_of_a_dated_section_that_is_not_committed = in_repository do |root|
    write(root, "", "#{FIRST}- A drum.\n")

    assert_equal ["CHANGELOG.md changes the section of 0.1.0, which was dated: put the change under Unreleased"], problems(root)
  end

  def test_fails_an_edit_of_a_dated_section_that_a_commit_made = in_repository do |root|
    commit(root, "", "#{FIRST}- A drum.\n")
    commit(root, "- A horn.\n", "#{FIRST}- A drum.\n")

    assert_equal 1, problems(root).size
  end

  def test_passes_a_dated_section_put_back_as_it_was = in_repository do |root|
    commit(root, "", "#{FIRST}- A drum.\n")
    commit(root, "", FIRST)

    assert_empty problems(root)
  end

  def test_leaves_the_links_below_the_last_section_out_of_it = in_repository do |root|
    write(root, "", "#{FIRST}\n[0.1.0]: https://example.com\n")

    assert_empty problems(root)
  end

  def test_holds_a_section_dated_again_after_a_revert_to_what_it_says_now = in_repository do |root|
    commit(root, "- A horn.\n", FIRST)
    commit(root, "", SECOND, FIRST)
    commit(root, "- A horn.\n", FIRST)
    commit(root, "", "#{SECOND}- A drum.\n", FIRST)

    assert_empty problems(root)
  end

  def test_passes_a_tag_that_the_commit_being_checked_does_not_contain = in_repository do |root|
    commit(root, "", SECOND, FIRST)
    git(root, "tag", "v0.2.0")
    git(root, "reset", "--quiet", "--hard", "HEAD~1")

    assert_empty problems(root)
  end

  def test_fails_when_a_tagged_release_has_no_section = in_repository do |root|
    git(root, "tag", "v0.1.0")
    write(root, "- A bell.\n")

    assert_equal ["CHANGELOG.md has no dated section for 0.1.0, which is tagged"], problems(root)
  end

  def test_passes_when_a_release_that_has_no_tag_is_taken_back = in_repository do |root|
    commit(root, "", SECOND, FIRST)
    write(root, "- A horn.\n", FIRST)

    assert_empty problems(root)
  end

  def test_fails_in_a_shallow_clone_which_cannot_tell_when_a_section_was_dated = in_repository do |root|
    commit(root, "- A drum.\n", FIRST)
    Dir.mktmpdir("dated-clone-") do |clone|
      git(clone, "clone", "--quiet", "--depth=1", "file://#{root}", ".")

      assert_equal ["CHANGELOG.md can't be checked in a shallow clone: fetch the whole history"], problems(clone)
    end
  end

  def test_passes_a_repository_with_no_commit_which_has_dated_nothing = Dir.mktmpdir("dated-") do |root|
    git(root, "init", "--quiet")
    write(root, "", FIRST)

    assert_empty problems(root)
  end

  def test_raises_when_git_fails = Dir.mktmpdir("dated-") do |root|
    git(root, "init", "--quiet")
    write(root, "", FIRST)
    File.write(File.join(root, ".git", "HEAD"), "nonsense\n")

    assert_raises(RuntimeError) { problems(root) }
  end

  private def problems(root) = Gate::DatedSections.new(root).problems

  private def in_repository
    Dir.mktmpdir("dated-") do |root|
      git(root, "init", "--quiet")
      # Git for Windows may check files out with CRLF, which .gitattributes
      # rules out in this repository.
      git(root, "config", "core.autocrlf", "false")
      commit(root, "", FIRST)
      yield root
    end
  end

  private def commit(root, unreleased, *sections)
    write(root, unreleased, *sections)
    git(root, "add", "CHANGELOG.md")
    git(root, "-c", "user.name=Test", "-c", "user.email=test@example.com", "-c", "commit.gpgsign=false", "commit", "--quiet", "--no-verify", "--message=change")
  end

  private def write(root, unreleased, *sections) = File.binwrite(File.join(root, "CHANGELOG.md"), ["# Changelog\n", "## [Unreleased]\n\n#{unreleased}", *sections].join("\n"))

  private def git(root, *)
    output, status = Open3.capture2e(Gate::GitHook::VARIABLES, "git", *, chdir: root)
    status.success? ? output.strip : flunk(output)
  end
end
