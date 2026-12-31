<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to install Foley

Foley needs Ruby 4.0 or later. It's written in Ruby alone, so nothing is compiled, and it doesn't bring any other gem with it.

## In a project

With a `Gemfile`, run this in the project's folder:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
bundle add foley
```
<!-- SPDX-SnippetEnd -->

## On its own

For a script without a `Gemfile`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
gem install foley
```
<!-- SPDX-SnippetEnd -->

## Check that it works

This prints the pitch of the A that orchestras tune to:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
ruby -rfoley -e 'puts Foley.hertz("A4")'
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
440.0
```
<!-- SPDX-SnippetEnd -->

Now you can [make a beat](../tutorials/make-a-beat.md).

If Ruby says `cannot load such file -- foley`, the gem went to another Ruby than the one that you ran. Compare `gem env home` with `ruby -e 'puts Gem.dir'`. In a project, start your programs with `bundle exec`.

## With a type checker

Foley comes with RBS signatures for everything public. For [Steep](https://github.com/soutaro/steep), list the library in your `Steepfile`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# Steepfile
target :app do
  signature "sig"
  check "lib"
  library "foley"
end
```
<!-- SPDX-SnippetEnd -->

Steep then refuses a filter of a kind that doesn't exist, or a class that lacks [what an instrument needs](write-an-instrument.md), before you run anything.

## Before a release

To use what's on the trunk and not released yet, take the gem from its repository:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# Gemfile
gem "foley", git: "https://github.com/motive-rb/Foley"
```
<!-- SPDX-SnippetEnd -->

Its sounds can change from one commit to the next.
