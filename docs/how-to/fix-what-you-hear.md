<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to fix clicks, distortion, and silence

Find what you hear, or the message that you see. Each has its usual causes, the most common first.

## A click at the end of a sound

The sound was cut off while it was still going.

- **Its `length` is too short.** Something that dies away needs about 5 times its `ring` or its `fall` in seconds, or 5 divided by its `decay`. [Units](../reference/units.md#fading) has a table of the three.
- **The desk ended,** or its `stop` came. Give the desk more `seconds`.
- **You want it that short.** Record it, and fade the last moments:

  <!--
  SPDX-SnippetBegin
  SPDX-License-Identifier: MIT-0
  SPDX-SnippetCopyrightText: 2026 setdef
  -->
  ```ruby
  require "foley"

  take = Foley::Take.new(rate: 48_000, seed: 42)
  string = Foley::Twang.new(pitch: 196.0, bright: 0.9, place: 0.2, ring: 1.5, length: 0.5)
  short = Foley::Clip.record(string, take).faded(0.05, take)
  ```
  <!-- SPDX-SnippetEnd -->

## A click at the start of a sound

The sound starts at full level. If its instrument has an `attack`, one of 0.002 seconds takes the click away and still sounds immediate. [`Air`](https://foley.setdef.com/docs/latest/Foley/Air.html), a `Twang`, a `Hat`, and some others don't have one, so [shape them with a level that rises](change-a-sound-while-it-plays.md#fade-a-sound-in-or-out) from 0. A drum or a key that clicks as it starts is as it should be.

A click before a sound that has a `landing` can be the start of the mix. What came before 0 was cut off, so the sound started in its middle. Play it later.

## Crackle, or a harsh buzz

The levels went past full scale, and a file can't hold more than that, so they were cut off flat. Look at the peak, which has to be below 0:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
kick = Foley::Kick.new(pitch: 48.0, sweep: 110.0, snap: 28.0, decay: 9.0, length: 0.5)
desk = Foley::Desk.new(seconds: 0.5).play(:kick, kick, at: 0.0, gain: 3.0)
Foley::Level.of(desk.record(take), rate: 48_000).peak.round(1) # => 9.4
```
<!-- SPDX-SnippetEnd -->

- **Write the file with `peak: -1.0`,** which turns the whole mix down to fit.
- **If one sound is harsh in a mix that fits,** it's louder than you think. A chord on a [`Pad`](https://foley.setdef.com/docs/latest/Foley/Pad.html), a [`Horn`](https://foley.setdef.com/docs/latest/Foley/Horn.html) with many harmonics, and a layer of several sounds all add up. Turn its play down.
- **If the file is fine and your player crackles,** you used `loudest`, which counts the samples alone. Use `peak`, which counts [what a player makes of them](../explanation/loudness-and-peaks.md#between-the-samples) too.

## Silence

- **You didn't keep the desk.** `play` and `strip` [return another desk](../explanation/descriptions-and-takes.md#a-sound-is-a-value). Look at `desk.plays.size`, and write `desk = desk.play(…)`.
- **You're on small speakers.** They can't play a kick at 48 hertz. Listen on headphones.
- **The sound is outside the mix.** A sound that starts after the desk's `seconds` isn't heard.
- **The pitch is too high.** A `Horn` or a [`Mouth`](https://foley.setdef.com/docs/latest/Foley/Mouth.html) whose pitch is above half the sample rate has nothing left but a little breath, and with a `human` of 0 it's silent.
- **Something multiplies by 0,** such as a `breath`, a `gain`, or a setting that moves and hasn't started to.

## The wrong pitch or the wrong speed

A clip was made at one sample rate and played at another. A recording of 48,000 samples a second, played at 44,100, is 9% longer and more than a semitone lower. Use the same `rate` for the [`Take`](https://foley.setdef.com/docs/latest/Foley/Take.html), the [`Wave`](https://foley.setdef.com/docs/latest/Foley/Wave.html), and the [`Level`](https://foley.setdef.com/docs/latest/Foley/Level.html). For files from elsewhere, see [how to use a recording](use-a-recording.md#match-the-rate).

## A setting that does nothing

- **The strip has another name.** `strip(:hat, …)` puts an empty strip on the desk when your plays are on `:hats`. Compare `desk.strips.keys` with what you typed.
- **The names are of two kinds.** `"kick"` and `:kick` are two strips. Use Symbols.
- **You're changing a `variation` of something exact.** A [`Kick`](https://foley.setdef.com/docs/latest/Foley/Kick.html) or a [`Bell`](https://foley.setdef.com/docs/latest/Foley/Bell.html) has nothing in it that varies. [Move its settings instead](vary-repeated-sounds.md#move-the-settings-a-little).
- **You're changing a room's `tail` on a desk.** It's only for [`Room#apply`](https://foley.setdef.com/docs/latest/Foley/Room.html#method-i-apply).

## Two sounds that sound like one

They have [the same noise](../explanation/seeds-and-variations.md#a-stream-for-each-class). Give each play another `variation`, and in a layer call `varied(1)` on one of the two.

## Error messages

Most of Foley's errors say what they need. These don't:

| Message | Cause |
| - | - |
| `comparison of Float with NaN failed`, or `comparison of Float with -32767 failed` | A level isn't a number. A [`Filter`](https://foley.setdef.com/docs/latest/Foley/Filter.html) or a [`Resonance`](https://foley.setdef.com/docs/latest/Foley/Resonance.html) has a `q` of 0, or an instrument of yours divides by 0. |
| `element size differs (… should be …)` | The clips that you gave to `Wave` have different lengths. Mix them on a desk, which makes both sides equally long. |
| `wrong number of arguments (given 0, expected 1)`, from [`Clip#map`](https://foley.setdef.com/docs/latest/Foley/Clip.html#method-i-map) | You gave [`Wave.new`](https://foley.setdef.com/docs/latest/Foley/Wave.html) or [`Level.of`](https://foley.setdef.com/docs/latest/Foley/Level.html#method-c-of) a clip. They take an Array, so write `[clip]`. |
| `undefined method 'length'` | You asked a sound made of others for its `length`. Only instruments have one. To find out how long such a sound is, record it, and ask `take.time(clip.size)`. |
| `can't modify frozen` … | You tried to add to `desk.plays` or `desk.strips`. Use `desk.play` and `desk.strip`. |

An error about `gain`, `pan`, or `pitch` that shows a `Proc` means that you gave a lambda. A setting that moves needs [an object with an `at` method](../reference/settings-that-move.md).
