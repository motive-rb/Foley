<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to make a voice

This guide shows you how to make a person, a creature, or a robot that sings, sighs, or growls. [`Mouth`](https://foley.setdef.com/docs/latest/Foley/Mouth.html) makes vowels. It can't make consonants, so it can't say words.

## Sing a note

Choose a pitch, a vowel, and how long:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

take = Foley::Take.new(rate: 48_000, seed: 42)
singer = Foley::Mouth.new(pitch: Foley.hertz("A3"), vowel: :ah, attack: 0.08, release: 0.2, length: 2.0)
clip = Foley::Clip.record(singer, take)
File.binwrite("singer.wav", Foley::Wave.new([clip], rate: 48_000, peak: -3.0).encoded)
```
<!-- SPDX-SnippetEnd -->

There are ten vowels: `:ah`, `:ae`, `:aw`, `:ee`, `:eh`, `:er`, `:ih`, `:oh`, `:oo`, and `:uh`.

## Choose who it is

The `size` is that of the mouth and throat, and the `pitch` is how high they're singing or speaking. Set both, because a person's voice goes up and down while their mouth stays as it is.

| Who | `size` | `pitch` when they speak, about |
| - | - | - |
| A man | 1.0 | 120 |
| A woman | 0.86 | 210 |
| A child | 0.8 | 270 |
| Something the size of a cat | 0.4 | 500 |
| Something the size of a bear | 1.7 | 60 |

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
child = singer.with(size: 0.8, pitch: 270.0)
```
<!-- SPDX-SnippetEnd -->

## Move from one sound to another

People hardly ever hold one pitch. Give the `pitch`, the `vowel`, or both as points in time, and the voice glides from each to the next:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
sigh = Foley::Mouth.new(pitch: { 0.0 => 165.0, 0.9 => 110.0 }, vowel: { 0.2 => :ah, 0.8 => :oo }, attack: 0.05, release: 0.3, length: 1.5)
question = Foley::Mouth.new(pitch: { 0.0 => 190.0, 0.25 => 180.0, 0.5 => 290.0 }, vowel: :uh, size: 0.86, attack: 0.03, release: 0.12, length: 0.55)
wow = Foley::Mouth.new(pitch: { 0.0 => 130.0, 0.4 => 210.0, 1.0 => 120.0 }, vowel: { 0.1 => :oo, 0.45 => :ah, 0.9 => :oo }, attack: 0.05, release: 0.25, length: 1.2)
```
<!-- SPDX-SnippetEnd -->

To hold something and then move on, give it twice. This one stays on "ee" for half a second, and is at "ah" a tenth of a second later:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
cry = singer.with(vowel: { 0.0 => :ee, 0.5 => :ee, 0.6 => :ah })
```
<!-- SPDX-SnippetEnd -->

## Growl

Turn `rough` up, from 0 to 1. Make the mouth larger and the pitch lower for something that you wouldn't want to meet:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
bear = Foley::Mouth.new(pitch: { 0.0 => 70.0, 0.4 => 58.0, 2.4 => 45.0 }, vowel: { 0.0 => :oh, 0.5 => :aw }, size: 1.7, rough: 0.85, attack: 0.25, release: 0.6, length: 2.4)
```
<!-- SPDX-SnippetEnd -->

For more weight, lay the creature over itself, lower and larger. The `varied` keeps the two from moving as one:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
monster = bear.over(bear.with(pitch: 38.0, size: 2.2).varied(1))
```
<!-- SPDX-SnippetEnd -->

## Make a choir

A `Mouth` is one singer. Put several on a desk, each with [another variation](vary-repeated-sounds.md), a slightly different size, and a different place:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = Foley::Desk.new(seconds: 4.0)
%w[A2 E3 A3 C#4 E4].each_with_index do |note, index|
  someone = Foley::Mouth.new(pitch: Foley.hertz(note), vowel: { 0.5 => :oo, 1.5 => :ah }, size: 1.05 - (index * 0.05), attack: 0.4, release: 0.8, length: 3.5)
  desk = desk.play(:choir, someone, at: 0.1, gain: 0.25, pan: (index - 2) * 0.35, variation: index)
end
```
<!-- SPDX-SnippetEnd -->

## Make a robot

With a `human` of 0, [the pitch and the loudness are exact](../explanation/seeds-and-variations.md#what-a-player-adds), and that alone sounds like a machine. Move the pitch in steps instead of glides, and it's a robot:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
robot = Foley::Mouth.new(pitch: { 0.0 => 110.0, 0.3 => 110.0, 0.301 => 147.0, 0.6 => 147.0, 0.601 => 98.0 }, vowel: { 0.0 => :eh, 0.3 => :oh, 0.6 => :ee }, attack: 0.005, release: 0.02, length: 0.9, human: 0)
```
<!-- SPDX-SnippetEnd -->

## If it's too loud, or too slow

A human voice can go past full scale, so give each play a `gain` of about 0.5, or write the file with [a `peak`](reach-a-loudness.md#if-you-only-need-it-loud-enough).

Low voices take longest to render, and small mouths longer than large ones, since both have more harmonics to work out. Work on a voice with a `length` of a second, and make it as long as it should be at the end.
