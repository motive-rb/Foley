<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Loudness and peaks

How a [`Level`](../../../lib/foley/level.rb) finds the highest level that's played, and brings a mix to a loudness.

## Nearly, and then exactly

What plays between two samples depends on 24 samples around it, and at 48 kHz it's worked out at 7 places between each two. In a Ruby loop, that's too slow for a whole mix, and the obvious ways around it don't work:

- Leaving out the quiet passages doesn't help with a steady sound, which can peak anywhere.
- With fewer samples or fewer places, the answer is another number.
- Foley is pure Ruby, which rules out an extension in C.

So a [`Passage`](../../../lib/foley/passage.rb) works out every level nearly, and then a few of them exactly:

1. [`Lanes`](../../../lib/foley/lanes.rb) puts hundreds of samples side by side in one big Integer, and the 24 factors for a place in another. One multiplication then gives the level at that place after every sample, since multiplying two such rows adds up the same products as the loop would.
2. The numbers were rounded to fit, so each level can be off, by `Place::ERROR` at most. `Crests` picks those that could still be higher than the highest found so far, and only those are worked out exactly.

Nothing higher is ever passed over, so the peak is the one that the loop would find. The limiter needs a level for every few samples and not only the highest, so `Highs` skips the second step and adds the error instead. For a limiter, a level that's a little too high is safe, and one that's too low isn't.

## Searching for a gain

How loud a mix comes out depends on how far its peaks are held down, and that depends on the gain. So the gain has to be searched for, and a try on the samples themselves takes seconds for a long mix. [`Tries`](../../../lib/foley/tries.rb) goes round in three steps:

1. `Search` looks for the gain on an `Outline`, which estimates the loudness from about a thousand stretches a second.
2. `Press` makes the sound with that gain, its peaks held by a `Limiter`.
3. The result is measured in full. When the estimate was off, the next try aims as much higher or lower.

## The same choice on every system

Each system's math library rounds a few results differently in the last place. Rounding to 16 bits hides that in a file. It doesn't hide a choice: if one gain wins over another by the last place, the whole file differs.

So `reaching` tries gains a hundredth of a decibel apart, rounds the factor with `Decibels.exact`, and takes the peaks that it holds down from whole numbers. Keep to that wherever Foley chooses something by comparing levels.
