# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Runs the proofs of test/proofs/: `ruby -w tasks/run_proofs.rb`, and any of
# Minitest's options. A proof's file ends in _proof.rb, not _test.rb, which
# keeps it out of the gate.

# As in tasks/run_tests.rb, a Ruby warning fails the run.
require "minitest"
require "minitest/error_on_warning"

root = File.expand_path("..", __dir__)
$LOAD_PATH.unshift(*%w[lib test].map { File.join(root, it) })

require "minitest/autorun"
Dir.glob("test/proofs/*_proof.rb", base: root).sort.each { require File.join(root, it) }
