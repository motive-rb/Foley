<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Reference

## Classes and methods

[The API reference](https://foley.setdef.com/docs/Foley.html) has a page for each class, with every method, its types, its defaults, and the errors that it raises. RDoculous makes it from the gem's signatures.

These are the classes and modules by what they're for.

| To | Use |
| - | - |
| Make a sound | One of the [instruments](instruments.md) |
| Make a sound out of others | [`Sound`](https://foley.setdef.com/docs/Foley/Sound.html), whose methods every instrument and clip has |
| Shape a sound | [`Filter`](https://foley.setdef.com/docs/Foley/Filter.html), [`Shake`](https://foley.setdef.com/docs/Foley/Shake.html), [`Follower`](https://foley.setdef.com/docs/Foley/Follower.html) |
| Render | [`Take`](https://foley.setdef.com/docs/Foley/Take.html), [`Clip`](https://foley.setdef.com/docs/Foley/Clip.html) |
| Mix | [`Desk`](https://foley.setdef.com/docs/Foley/Desk.html), [`Strip`](https://foley.setdef.com/docs/Foley/Strip.html), [`Play`](https://foley.setdef.com/docs/Foley/Play.html), [`Room`](https://foley.setdef.com/docs/Foley/Room.html) |
| Finish and write | [`Level`](https://foley.setdef.com/docs/Foley/Level.html), [`Master`](https://foley.setdef.com/docs/Foley/Master.html), [`Wave`](https://foley.setdef.com/docs/Foley/Wave.html) |
| Convert and check a pitch | [`Foley.hertz`](https://foley.setdef.com/docs/Foley.html#method-c-hertz), [`Foley.cents`](https://foley.setdef.com/docs/Foley.html#method-c-cents) |
| Write an instrument | [`_Instrument`](https://foley.setdef.com/docs/Foley/_Instrument.html), [`_NoisyInstrument`](https://foley.setdef.com/docs/Foley/_NoisyInstrument.html), [`_Sound`](https://foley.setdef.com/docs/Foley/_Sound.html), [`Timed`](https://foley.setdef.com/docs/Foley/Timed.html), [`Noisy`](https://foley.setdef.com/docs/Foley/Noisy.html), [`Voice`](https://foley.setdef.com/docs/Foley/Voice.html), [`Curve`](https://foley.setdef.com/docs/Foley/Curve.html), [`Ringer`](https://foley.setdef.com/docs/Foley/Ringer.html), [`WhiteNoise`](https://foley.setdef.com/docs/Foley/WhiteNoise.html), [`Hiss`](https://foley.setdef.com/docs/Foley/Hiss.html) |
| Write an effect | [`_Change`](https://foley.setdef.com/docs/Foley/_Change.html), [`Biquad`](https://foley.setdef.com/docs/Foley/Biquad.html), [`Gains`](https://foley.setdef.com/docs/Foley/Gains.html), [`Delay`](https://foley.setdef.com/docs/Foley/Delay.html), [`Comb`](https://foley.setdef.com/docs/Foley/Comb.html), [`Allpass`](https://foley.setdef.com/docs/Foley/Allpass.html), [`Reverberator`](https://foley.setdef.com/docs/Foley/Reverberator.html) |

## Tables

- [Instruments](instruments.md): which one makes which sound, and how loud each can get.
- [Settings that move](settings-that-move.md): which settings can change while a sound plays, and by which clock.
- [Units](units.md): what each number counts, and how to convert it.
- [WAVE files](wave-files.md): what's in a file that Foley writes.
- [Terms](terms.md): Foley's words, and the words that other audio programs use for the same things.
