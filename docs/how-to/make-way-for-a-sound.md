<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to make one sound make way for another

When two sounds want the same space, turn one of them down while the other plays. This guide shows you three ways, by what the other sound is like.

| The other sound | Use |
| - | - |
| Hits, such as a kick drum | [A strip that dips](#dip-at-each-hit) |
| Goes on for a while, and gets louder and quieter, such as a voice | [A gain that follows it](#follow-a-voice) |
| Starts and ends at times that you know | [A gain that you write](#write-it-by-hand) |

The examples share this music, which is a chord, and a kick drum:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

take = Foley::Take.new(rate: 48_000, seed: 42)
music = Foley::Pad.new(pitches: %w[A2 E3 A3 C#4].map { Foley.hertz(it) }, detune: 1.003, chorus: 0.3, attack: 0.5, release: 1.0, length: 6.0)
kick = Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.35)
```
<!-- SPDX-SnippetEnd -->

## Dip at each hit

Tell the strip that makes way how far it `dips`, from 0 to 1, and `under` which strip:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desk = Foley::Desk.new(seconds: 6.0)
  .strip(:music, gain: 0.15, dips: 0.7, under: :kick, recovery: 0.3)
  .play(:music, music, at: 0.0)
12.times { |beat| desk = desk.play(:kick, kick, at: beat * 0.5) }
```
<!-- SPDX-SnippetEnd -->

The music loses 0.7 of its level as each kick lands, and is back 0.3 seconds later. The dip is the same however loud the kick is, since it goes by when the kick plays.

- **To hear the music pump,** as in dance music, use a deep dip and a `recovery` that's nearly as long as a beat.
- **To clear a space that nobody notices,** use a dip of 0.3 to 0.5, and a `recovery` of 0.1 to 0.2.

## Follow a voice

Record the voice where it plays in the mix, measure how loud it is over time, and give that to the music's `gain`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
voice = Foley::Mouth.new(pitch: { 0.0 => 130.0, 0.8 => 180.0, 2.0 => 120.0 }, vowel: { 0.0 => :ah, 1.5 => :oh }, attack: 0.1, release: 0.4, length: 2.0)

late = Foley::Clip.record(voice.delayed(2.0), take)
loudness = late.scaled(3.0).following(over: 0.3, rate: 48_000)

desk = Foley::Desk.new(seconds: 6.0)
  .strip(:music, gain: loudness.between(0.15, 0.03))
  .play(:music, music, at: 0.0)
  .play(:voice, voice, at: 2.0, gain: 0.5)
```
<!-- SPDX-SnippetEnd -->

- **`delayed(2.0)`** is there because [a strip's settings go by the time of the mix](../explanation/time-and-cues.md#two-clocks). The voice plays 2 seconds in, so the recording that the music follows has to have it there too.
- **`over`** is how long a stretch each answer counts. At 0.3 seconds, the music follows phrases, and not each wobble.
- **`between(0.15, 0.03)`** is the music's gain when the voice is silent, and when it's at full scale.
- **`scaled(3.0)`** makes the followed copy louder, so that the music gets most of the way down. Nobody hears the copy.

To see how far the music goes down, ask for its gain at a time:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
[1.0, 3.0, 5.0].map { |time| loudness.between(0.15, 0.03).at(time).round(3) } # => [0.15, 0.057, 0.15]
```
<!-- SPDX-SnippetEnd -->

## Write it by hand

When you know when the other sound starts and ends, say so. This needs [DopeSheet](https://github.com/motive-rb/DopeSheet), or a class of yours with an `at` method:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "dope_sheet"

quieter = DopeSheet::Dial.steady(0.15, ease: :smooth).turn(0.04, at: 1.7, over: 0.3).turn(0.15, at: 4.0, over: 0.8)
desk = desk.strip(:music, gain: quieter)
```
<!-- SPDX-SnippetEnd -->

Start the turn before the other sound does. Music that's already down when the first word comes sounds as if somebody planned it.

## If nothing dips

- **`KeyError` when you record** means that the desk doesn't have the strip that you named with `under`. Check its spelling.
- **`ArgumentError` when you record** means that a strip has `dips` and no `under`.
- **The dip is in the wrong place** when a sound on the other strip [has a `landing`](land-on-a-cue.md#say-which-moment-lands). The strip is at its lowest when that sound lands, which can be later than when it starts.
