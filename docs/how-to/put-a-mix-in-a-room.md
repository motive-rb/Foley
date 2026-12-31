<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to put a mix in a room

Sounds without echoes seem to come from nowhere. This guide shows you how to put a mix in a space, choose how large it is, and decide how far into it each part stands.

## Give the desk a room

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

room = Foley::Room.new(feedback: 0.8, damping: 0.45, spread: 23, tail: 0.0, level: 0.2)
knock = Foley::Thump.new(pitch: 110.0, drop: 0.25, glide: 0.03, fall: 0.035, attack: 0.002, length: 0.2)
voice = Foley::Mouth.new(pitch: 130.0, vowel: :ah, attack: 0.05, release: 0.2, length: 0.8)

desk = Foley::Desk.new(seconds: 4.0, room:)
  .play(:door, knock, at: 0.5, gain: 0.6)
  .play(:voice, voice, at: 1.5, gain: 0.3)
```
<!-- SPDX-SnippetEnd -->

Everything on the desk now echoes. The sounds themselves don't change, because the desk adds the echoes to them.

Leave time at the end of the desk. Echoes that are still sounding when `seconds` run out are cut off. The room's `tail` is for a clip by itself, and has no effect on a desk.

## Choose the size

How long echoes last depends on the `feedback`. This table has the time that they take to fall silent, which is to fall by 60 decibels, at 48,000 samples a second with a `damping` of 0.45:

| `feedback` | Seconds | Like |
| - | - | - |
| 0.5 | 0.14 | A closet |
| 0.72 | 0.25 | A furnished bedroom |
| 0.8 | 0.35 | A kitchen |
| 0.85 | 0.5 | A classroom |
| 0.9 | 0.7 | A large, bare room |
| 0.95 | 1.5 | A hall |
| 0.98 | 3.8 | A cave |

The `feedback` has to stay below 1. At 1, the echoes never end, and above it they grow until the file is nothing but noise.

The first echoes always come as soon as a small room's do, about 12 milliseconds after the sound. So a hall made this way is long, but it isn't wide.

## Choose what it's made of

The `damping` is how much of its highs each echo loses, from 0 to 1.

- **For tiles, glass, or stone,** use 0.1 to 0.3.
- **For a room with furniture,** use 0.4 to 0.6.
- **For curtains and carpet,** use 0.7 to 0.9.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
bathroom = room.with(feedback: 0.85, damping: 0.15)
```
<!-- SPDX-SnippetEnd -->

## Set how much there is

The room's `level` multiplies all of the echoes. Start at 0.15 to 0.25. People notice too much echo sooner than too little, so raise it until you hear it, and then take a quarter of it away.

A strip's `share` is how much of that part goes to the room, from 0 to 1, and it's all of it until you say otherwise. More echo sounds farther away:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = desk
  .strip(:voice, share: 0.4)
  .strip(:door, share: 1.0)
```
<!-- SPDX-SnippetEnd -->

Give a small share, or none, to these:

- **Low sounds,** such as a kick or a bass, which turn an echo into a rumble.
- **What's close to the listener,** such as a narrator or the click of a button.
- **What isn't in the room,** such as wind outside the window.

## Leave a room

A `share` [can move](change-a-sound-while-it-plays.md#move-a-whole-strip), so a sound can walk away. This one needs [DopeSheet](https://github.com/motive-rb/DopeSheet), or a class of yours with an `at` method:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "dope_sheet"

desk = desk.strip(
  :voice,
  gain: DopeSheet::Tween.new(from: 1.0, to: 0.4, start: 1.5, duration: 2.0),
  share: DopeSheet::Tween.new(from: 0.2, to: 1.0, start: 1.5, duration: 2.0),
)
```
<!-- SPDX-SnippetEnd -->

## Give one clip echoes

Without a desk, `apply` returns the echoes of a clip alone, left and right. Here the `tail` counts: it's how long the echoes go on after the clip. Mix them with the clip:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
take = Foley::Take.new(rate: 48_000, seed: 42)
clip = Foley::Clip.record(knock, take)
sides = room.with(tail: 0.5).apply(clip, take).map { |echoes| Foley::Clip.mix([clip, echoes], take) }
File.binwrite("knock.wav", Foley::Wave.new(sides, rate: 48_000, peak: -1.0).encoded)
```
<!-- SPDX-SnippetEnd -->

## If the room changes size

A room's delays are counted in samples. At 96,000 samples a second, the same room is half as large as at 48,000, and at 44,100 a little larger. Choose your rate first, and then your room.
