<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Held notes

How a `Horn` and a `Mouth` get from their settings to a wave. Both include [`Sustained`](../../../lib/foley/sustained.rb).

## The way of a note

A [`Note`](../../../lib/foley/note.rb) is a pitch and how loud each harmonic is. Everything that shapes a note works on that list, 200 times a second, and only the last step works on samples:

1. `note(time)`, on the instrument, gives the note as it's written.
2. `Touch` does what a player does unasked: the pitch, the loudness, and each harmonic stray.
3. `Stroke` dulls it at its start and its end.
4. The note goes its way: through a `Tract` for a mouth, or `OpenAir` for a horn.
5. `Held` leaves out the harmonics that are too high for the rate, and adds up the others for each sample.

[`Player`](../../../lib/foley/player.rb) then adds the breath, and makes the note rise and fall. `Unison` adds the players together.

What a player does has to come before the note's way. The peaks of a mouth then stay where they are while the pitch shakes, as a throat's do. Put a new habit of players in [`Touch`](../../../lib/foley/touch.rb), and a new thing for the sound to pass through in a class like [`Tract`](../../../lib/foley/tract.rb).

## Straying

What a player strays by is drawn from a [`Chance`](../../../lib/foley/chance.rb) once, and depends on the time alone from then on. So a time can be asked for twice, or late, and the answer is the same. Only the phase of a `Held`, the noise in the breath, and the flaps of a growl go from sample to sample.

An exact note isn't a second way through the code. It's a human one whose draws reach 0. Draw through `Chance#lean`, `#near`, or `#wander`, which all multiply by `human`, and that stays true.

Every instrument strays by the same amounts. A `Horn` is a list of harmonics, so nothing in it says whether it's a trumpet or a violin.
