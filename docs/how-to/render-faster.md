<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to render faster

Foley works out every sample in Ruby, 48,000 for each second of each sound. A mix of a few drums takes less time to render than to play. One of many held notes takes longer. Work through these in order, since the first ones cost you the least.

## Turn on YJIT

Ruby's compiler, YJIT, about halves the time. It's off until you ask for it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
ruby --yjit mix.rb
```
<!-- SPDX-SnippetEnd -->

To have it on for every program that you start from a shell, set `RUBYOPT=--yjit`. To turn it on inside a program, call it before you render:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
RubyVM::YJIT.enable if defined?(RubyVM::YJIT.enable)
```
<!-- SPDX-SnippetEnd -->

The files are the same with it and without it.

## Render less while you work

- **Hear one part.** `desk.only(:horns).record(take)` leaves out the rest.
- **Hear the start.** `desk.with(seconds: 4.0)` renders nothing past 4 seconds.
- **Use a lower rate for drafts.** A [`Take`](https://foley.setdef.com/docs/latest/Foley/Take.html) with a `rate` of 24,000 takes half as long. It loses everything above 12,000 hertz, a room sounds twice as large, and noise comes out different, so use the real rate before you judge a sound.

## Keep what hasn't changed

A strip sounds the same alone as in the mix. So in a program that stays open, such as `irb`, keep each strip that you've rendered, and mix the kept ones:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

KEPT = {}

def render(desk, take)
  parts = desk.strips.keys.map do |name|
    part = desk.only(name)
    KEPT[[part, take]] ||= part.record(take)
  end
  parts.transpose.map { |sides| Foley::Clip.mix(sides, take) }
end
```
<!-- SPDX-SnippetEnd -->

Change one part of the desk, call `render` again, and only that part is rendered. Pass the same `Take` object each time, since another one renders everything anew. This works because equal desks are equal keys, so any [class of yours](write-an-instrument.md) that's in a desk has to be a `Data` or a `Struct`, or have an `eql?` and a `hash`.

## Render the strips side by side

Ruby runs one thread at a time, so use processes. With [the parallel gem](https://github.com/grosser/parallel), on a system that can fork, such as Linux or macOS:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "parallel"

def render_side_by_side(desk, take)
  parts = Parallel.map(desk.strips.keys, in_processes: 4) { |name| desk.only(name).record(take) }
  parts.transpose.map { |sides| Foley::Clip.mix(sides, take) }
end
```
<!-- SPDX-SnippetEnd -->

The more evenly the work is spread over your strips, the more time you save. You always wait for the slowest one.

## Spend less on each sound

This is about how long a second of each takes, next to a second of a [`Kick`](https://foley.setdef.com/docs/latest/Foley/Kick.html):

| Sound | Times a `Kick` |
| - | - |
| [`Hat`](https://foley.setdef.com/docs/latest/Foley/Hat.html), [`Air`](https://foley.setdef.com/docs/latest/Foley/Air.html), [`Hit`](https://foley.setdef.com/docs/latest/Foley/Hit.html), [`Crash`](https://foley.setdef.com/docs/latest/Foley/Crash.html), [`Tone`](https://foley.setdef.com/docs/latest/Foley/Tone.html), [`Pluck`](https://foley.setdef.com/docs/latest/Foley/Pluck.html), [`Thump`](https://foley.setdef.com/docs/latest/Foley/Thump.html), [`Bass`](https://foley.setdef.com/docs/latest/Foley/Bass.html) | 0.5 to 1 |
| [`Burst`](https://foley.setdef.com/docs/latest/Foley/Burst.html), [`Bell`](https://foley.setdef.com/docs/latest/Foley/Bell.html), [`Scrape`](https://foley.setdef.com/docs/latest/Foley/Scrape.html), [`Pad`](https://foley.setdef.com/docs/latest/Foley/Pad.html) | 1 to 1.5 |
| [`Twang`](https://foley.setdef.com/docs/latest/Foley/Twang.html), [`Slide`](https://foley.setdef.com/docs/latest/Foley/Slide.html) | 3 |
| [`Horn`](https://foley.setdef.com/docs/latest/Foley/Horn.html) with 4 harmonics, [`Metal`](https://foley.setdef.com/docs/latest/Foley/Metal.html) with 3 partials | 5 |
| [`Swish`](https://foley.setdef.com/docs/latest/Foley/Swish.html) | 7 |
| `Horn` with 40 harmonics | 12 |
| [`Mouth`](https://foley.setdef.com/docs/latest/Foley/Mouth.html) | 10 to 20, and the most for a low voice |
| `Horn` with 5 players | 20 |

A filter adds 0.6, and one that moves 1.5. A room adds 4 for each second of the mix, however much is in it.

- **Give a `Horn` fewer harmonics,** or fewer `players`. Three sound nearly as full as five.
- **Reuse a slow sound.** Record it to a clip once, and play the clip as often as you like. Every play is then exactly alike, so [vary something else](vary-repeated-sounds.md#move-the-settings-a-little).

  <!--
  SPDX-SnippetBegin
  SPDX-License-Identifier: MIT-0
  SPDX-SnippetCopyrightText: 2026 setdef
  -->
  ```ruby
  take = Foley::Take.new(rate: 48_000, seed: 42)
  section = Foley::Horn.new(pitch: 220.0, harmonics: [0.5, 0.4, 0.25, 0.15], breath: 0.8, attack: 0.05, release: 0.1, length: 1.0, players: 5)
  chord = Foley::Clip.record(section, take)
  desk = Foley::Desk.new(seconds: 4.0)
  4.times { |bar| desk = desk.play(:horns, chord, at: bar * 1.0, gain: 0.2) }
  ```
  <!-- SPDX-SnippetEnd -->
- **Measure once.** [`Level#loudness`](https://foley.setdef.com/docs/latest/Foley/Level.html#method-i-loudness) and [`Level#peak`](https://foley.setdef.com/docs/latest/Foley/Level.html#method-i-peak) go through the whole mix. Keep the answer, and leave measuring out of drafts.
