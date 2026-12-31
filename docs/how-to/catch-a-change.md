<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to catch a change in a sound

You change one instrument, and want to be sure that the others are as they were. Or you update Foley, and want to know whether your sounds are different. This guide shows you how to write a test that fails when a sound isn't what it was.

## Compare the files

The same description, rate, and seed give [the same file](../reference/wave-files.md#what-stays-the-same), byte for byte, on every system. So keep a digest of each file, and compare:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "digest"
require "foley"

take = Foley::Take.new(rate: 48_000, seed: 42)
kick = Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.5)
file = Foley::Wave.new([Foley::Clip.record(kick, take)], rate: 48_000).encoded
Digest::SHA256.hexdigest(file)[0, 16] # => "391797847c1f08f1"
```
<!-- SPDX-SnippetEnd -->

In a project, make that a test. List your sounds in one place, with a method that gives the digest of each:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# sounds.rb
require "digest"
require "foley"

SOUNDS = {
  "kick" => Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.5),
  "hat" => Foley::Hat.new(decay: 70.0, length: 0.06),
}.freeze

# The digest of each sound's file, by its name.
def digests = SOUNDS.transform_values do |sound|
  clip = Foley::Clip.record(sound, Foley::Take.new(rate: 48_000, seed: 42))
  Digest::SHA256.hexdigest(Foley::Wave.new([clip], rate: 48_000).encoded)
end
```
<!-- SPDX-SnippetEnd -->

Listen to the sounds. When they're right, write their digests to a file, and commit it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
ruby -rjson -r./sounds -e 'File.write("test/sounds.json", JSON.pretty_generate(digests))'
```
<!-- SPDX-SnippetEnd -->

Then compare the two. This test uses [Minitest](https://github.com/minitest/minitest), and a sound that you add fails until you've written its digest too:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# test/sounds_test.rb
require "json"
require "minitest/autorun"
require_relative "../sounds"

class SoundsTest < Minitest::Test
  EXPECTED = JSON.parse(File.read(File.join(__dir__, "sounds.json")))

  digests.each do |name, digest|
    define_method("test_#{name}_sounds_as_it_did") { assert_equal EXPECTED.fetch(name, "no digest yet"), digest }
  end
end
```
<!-- SPDX-SnippetEnd -->

When you change a sound on purpose, listen to it, and then write the digests again.

> [!WARNING]
> Compare files, and not the `levels` of clips. Those are Floats, whose last digit can differ between two systems. Rounded to the 16 bits of a file, they're the same.

## Find what changed in a mix

The digest of a whole mix changes when anything in it does. Take a digest of each strip as well, and you can see which part it was:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = Foley::Desk.new(seconds: 1.0)
  .play(:kick, kick, at: 0.0)
  .play(:hats, Foley::Hat.new(decay: 70.0, length: 0.06), at: 0.5)

digests = desk.strips.keys.to_h do |name|
  [name, Digest::SHA256.hexdigest(Foley::Wave.new(desk.only(name).record(take), rate: 48_000).encoded)[0, 8]]
end
digests.keys # => [:kick, :hats]
```
<!-- SPDX-SnippetEnd -->

A change to the kick leaves the digest of the hats alone.

## Compare without rendering

[Descriptions are values](../explanation/descriptions-and-takes.md), so you can compare them with `==`. That's immediate, and it shows what somebody changed in the code:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
changed = desk.play(:hats, Foley::Hat.new(decay: 70.0, length: 0.06), at: 0.75, variation: 1)
changed == desk # => false
(changed.plays - desk.plays).map(&:at) # => [0.75]
changed.only(:kick) == desk.only(:kick) # => true
```
<!-- SPDX-SnippetEnd -->

It can't show that a new version of Foley renders the same description differently. Only the files can.

## When Foley changes a sound

A new version can change how an instrument sounds. [The changelog](../../CHANGELOG.md) says which, and how to keep the old sound where there's a way. `Gemfile.lock` keeps your project on one version until you run `bundle update foley`, so commit it, update on purpose, and listen to each sound whose test fails.
