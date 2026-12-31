<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to write a tune

This guide shows you how to turn a list of notes into a melody with a bass and chords under it, and how to check that it's in tune.

## Write the notes down

Write a tune as pairs: a note's name, and how many beats it lasts. `nil` is a rest.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

BEAT = 60.0 / 96 # 96 beats a minute, in seconds.
MELODY = [["E4", 1], ["G4", 1], ["A4", 1.5], ["G4", 0.5], ["E4", 1], [nil, 1], ["D4", 2]]
```
<!-- SPDX-SnippetEnd -->

A name is a capital letter, then `#` for a sharp or `b` for a flat, then the octave, as in `"F#3"` or `"Bb4"`. Middle C is `"C4"`. [`Foley.hertz`](https://foley.setdef.com/docs/latest/Foley.html#method-c-hertz) turns a name into a frequency, which is what an instrument's `pitch` takes.

## Play them one after another

Choose one from [the instruments](../reference/instruments.md), describe it once, and use `with` for each note. Keep the time as you go:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
string = Foley::Twang.new(pitch: 440.0, bright: 0.7, place: 0.2, ring: 0.8, length: 2.5)
desk = Foley::Desk.new(seconds: (8 * BEAT) + 2.5)

time = 0.0
MELODY.each_with_index do |(note, beats), index|
  desk = desk.play(:melody, string.with(pitch: Foley.hertz(note)), at: time, gain: 0.7, variation: index) if note
  time += beats * BEAT
end
```
<!-- SPDX-SnippetEnd -->

Three things in there are easy to miss:

- **The `variation`** gives each note [a different pluck](vary-repeated-sounds.md). Without it, they all start with the same noise.
- **The desk is longer than the tune,** by the 2.5 seconds that the last note rings for. A sound that's still going when the desk ends is cut off.
- **The notes overlap.** A plucked string rings on while the next one starts, as on a guitar.

An instrument that holds its note, such as a [`Horn`](https://foley.setdef.com/docs/latest/Foley/Horn.html), a [`Bass`](https://foley.setdef.com/docs/latest/Foley/Bass.html), or a [`Pad`](https://foley.setdef.com/docs/latest/Foley/Pad.html), stops at the end of its `length`. Give each note the length of its beats:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
horn = Foley::Horn.new(pitch: 220.0, harmonics: [0.5, 0.4, 0.25, 0.15], breath: 0.7, attack: 0.05, release: 0.1, length: 1.0)
note, beats = MELODY.first
horn.with(pitch: Foley.hertz(note), length: beats * BEAT)
```
<!-- SPDX-SnippetEnd -->

## Add a bass and chords

Give each part a strip, so that you can [balance them later](balance-a-mix.md). A `Pad` plays a whole chord, and its notes add up, so its gain is low:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
CHORDS = [%w[E3 G3 B3], %w[D3 F#3 A3]]
ROOTS = %w[E2 D2]

bass = Foley::Bass.new(pitch: 82.4, overtone: Foley::Partial.new(2, 0.35), attack: 0.01, decay: 0.8, release: 0.05, length: 4 * BEAT)
CHORDS.zip(ROOTS).each_with_index do |(chord, root), bar|
  pad = Foley::Pad.new(pitches: chord.map { Foley.hertz(it) }, detune: 1.003, chorus: 0.3, attack: 0.4, release: 0.5, length: 4 * BEAT)
  desk = desk.play(:chords, pad, at: bar * 4 * BEAT, gain: 0.06)
  desk = desk.play(:bass, bass.with(pitch: Foley.hertz(root)), at: bar * 4 * BEAT, gain: 0.3)
end

take = Foley::Take.new(rate: 48_000, seed: 42)
clips = desk.record(take)
File.binwrite("tune.wav", Foley::Wave.new(clips, rate: 48_000, peak: -1.0).encoded)
```
<!-- SPDX-SnippetEnd -->

## Move the tune up or down

To play a tune in another key, multiply every frequency by the same number. A semitone is the twelfth root of 2:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
def up(note, semitones) = Foley.hertz(note) * (2**(semitones / 12.0))

up("E4", 5).round(2) # => 440.0
```
<!-- SPDX-SnippetEnd -->

Use a number below 0 to go down.

## Check the tuning

A note can come out wrong in [a sound that you built yourself](write-an-instrument.md). [`Foley.cents`](https://foley.setdef.com/docs/latest/Foley.html#method-c-cents) measures how far a recording is from the pitch that you meant. There are 100 cents in a semitone, and few listeners notice less than 5.

Record the melody alone, and measure one note of it, here the first:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
melody = desk.only(:melody).record(take).first
Foley.cents(melody, from: Foley.hertz("E4"), rate: 48_000, during: 0.0..BEAT).abs < 5 # => true
```
<!-- SPDX-SnippetEnd -->

Above 0 is sharp, and below 0 is flat. When the answer surprises you:

- **`nil`** means that there isn't one clear pitch. That's normal for a drum, a chord, noise, or a stretch with two notes in it, so choose a `during` with one note alone.
- **A few cents flat below 60 hertz** can be the measurement. A low E at 41.2 hertz that's in tune can read as 4 cents flat.
- **About 1,200 cents sharp** means that the sound's lowest tone is much quieter than those above it. `Foley.cents` then measures the octave above. The note itself is where you put it.
