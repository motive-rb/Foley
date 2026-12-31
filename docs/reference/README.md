<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Reference

## Classes and methods

[The API reference](https://foley.setdef.com/docs/latest/Foley.html) has a page for each class, with every method, its types, its defaults, and the errors that it raises. RDoculous makes it from the gem's signatures.

These are the classes and modules by what they're for.

| To | Use |
| - | - |
| Make a sound | One of the [instruments](instruments.md) |
| Make a sound out of others | [`Sound`](https://foley.setdef.com/docs/latest/Foley/Sound.html), whose methods every instrument and clip has |
| Shape a sound | [`Filter`](https://foley.setdef.com/docs/latest/Foley/Filter.html), [`Shake`](https://foley.setdef.com/docs/latest/Foley/Shake.html), [`Follower`](https://foley.setdef.com/docs/latest/Foley/Follower.html) |
| Render | [`Take`](https://foley.setdef.com/docs/latest/Foley/Take.html), [`Clip`](https://foley.setdef.com/docs/latest/Foley/Clip.html) |
| Mix | [`Desk`](https://foley.setdef.com/docs/latest/Foley/Desk.html), [`Strip`](https://foley.setdef.com/docs/latest/Foley/Strip.html), [`Play`](https://foley.setdef.com/docs/latest/Foley/Play.html), [`Room`](https://foley.setdef.com/docs/latest/Foley/Room.html) |
| Finish and write | [`Level`](https://foley.setdef.com/docs/latest/Foley/Level.html), [`Master`](https://foley.setdef.com/docs/latest/Foley/Master.html), [`Wave`](https://foley.setdef.com/docs/latest/Foley/Wave.html) |
| Convert and check a pitch | [`Foley.hertz`](https://foley.setdef.com/docs/latest/Foley.html#method-c-hertz), [`Foley.cents`](https://foley.setdef.com/docs/latest/Foley.html#method-c-cents) |
| Write an instrument | [`_Instrument`](https://foley.setdef.com/docs/latest/Foley/_Instrument.html), [`_NoisyInstrument`](https://foley.setdef.com/docs/latest/Foley/_NoisyInstrument.html), [`_Sound`](https://foley.setdef.com/docs/latest/Foley/_Sound.html), [`Timed`](https://foley.setdef.com/docs/latest/Foley/Timed.html), [`Noisy`](https://foley.setdef.com/docs/latest/Foley/Noisy.html), [`Voice`](https://foley.setdef.com/docs/latest/Foley/Voice.html), [`Curve`](https://foley.setdef.com/docs/latest/Foley/Curve.html), [`Ringer`](https://foley.setdef.com/docs/latest/Foley/Ringer.html), [`WhiteNoise`](https://foley.setdef.com/docs/latest/Foley/WhiteNoise.html), [`Hiss`](https://foley.setdef.com/docs/latest/Foley/Hiss.html) |
| Write an effect | [`_Change`](https://foley.setdef.com/docs/latest/Foley/_Change.html), [`Biquad`](https://foley.setdef.com/docs/latest/Foley/Biquad.html), [`Gains`](https://foley.setdef.com/docs/latest/Foley/Gains.html), [`Delay`](https://foley.setdef.com/docs/latest/Foley/Delay.html), [`Comb`](https://foley.setdef.com/docs/latest/Foley/Comb.html), [`Allpass`](https://foley.setdef.com/docs/latest/Foley/Allpass.html), [`Reverberator`](https://foley.setdef.com/docs/latest/Foley/Reverberator.html) |

## Tables

- [Instruments](instruments.md): which one makes which sound, and how loud each can get.
- [Settings that move](settings-that-move.md): which settings can change while a sound plays, and by which clock.
- [Units](units.md): what each number counts, and how to convert it.
- [WAVE files](wave-files.md): what's in a file that Foley writes.
- [Terms](terms.md): Foley's words, and the words that other audio programs use for the same things.
