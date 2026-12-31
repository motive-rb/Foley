<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Seeds, variations, and human playing

Noise is chance: white noise is one random number after another. A player is chance too, since nobody plays a note the same way twice. Yet Foley gives you the same file every time. This page is about how both can be true, and why it matters that they are.

## Chance that repeats

A computer's random numbers aren't random. They come from a formula that starts from a number, the seed, and goes on in a way that looks like chance. Start from the same seed, and you get the same numbers.

So a [`Take`](https://foley.setdef.com/docs/latest/Foley/Take.html) with a seed of 42 has a certain rain in it. The rain sounds as random as any other. But it's *that* rain, tomorrow as well, and on another computer. If you like it, you have it. If you don't, try 43.

For someone who composes in code, this is worth a lot. When you change the bass and render again, the rain stays as it was, so if the mix sounds better, that was the bass.

## A stream for each class

It's easy to get this almost right. Give a program one seed and one stream of random numbers, and every sound draws from it in turn. It repeats, as long as nothing changes. But add one hi-hat at the start, and it uses up a few thousand numbers. Every sound after it now gets different ones, and the whole mix changes because of one hat.

In Foley, each class of sound has a stream that starts from its beginning, chosen by the seed and the name of the class. A hat's noise doesn't depend on what else is on the desk, or on the order in which things are rendered. It doesn't depend on the hat's settings either, so when you make the hat longer, it's the same hat, for longer.

There's a cost, and you'll meet it. Two hats are the same noise. Two bursts on top of each other are one burst, twice as loud. Foley could have hidden that by counting the hats and giving each one other noise, and then you'd be back where you started, with a new hat at the start changing all the others.

## Variations

So you say which one you mean. A `variation` is a number that you give to a play: this is hat 7. It has other noise than hat 6, and it will still be hat 7 when there's another hat in front of it.

Drum machines had the same trouble in the 1980s. They played one recording of a snare, over and over, and a fast roll sounded like a machine gun. Samplers now store several recordings of each drum, and take them in turn, which is called round robin. A variation does the same job, with as many recordings as there are numbers. [How to vary repeated sounds](../how-to/vary-repeated-sounds.md) has the practice.

## What a player adds

Repeated noise isn't the only thing that gives a machine away. Hold one note on a cheap electronic organ, and then listen to a person hold it on a horn. The organ's note is perfect, and after a second you've stopped listening.

The person's note is a mess, if you look closely. It starts a little flat, slides up, goes past, and settles. Its loudness drifts. The high harmonics arrive late, because it takes a moment for a column of air to get going, and at the end they're the first to go. There's breath in it. No single one of these is something that you'd notice, but you notice when none of them is there.

Foley's [`Horn`](https://foley.setdef.com/docs/latest/Foley/Horn.html) and [`Mouth`](https://foley.setdef.com/docs/latest/Foley/Mouth.html) do all of that unless you turn it off, as much of it as their `human` is. At 1, it's a good player. At 0, the note is exact, and that's sometimes what you want: an organ, an alarm, a robot. The size of each effect comes from what people have measured in players, such as a pitch that wanders by about 6 cents.

A [`Shake`](https://foley.setdef.com/docs/latest/Foley/Shake.html) is the one part of this that a player does on purpose. Even there, no two turns are alike when somebody `human` does it.

A section is more of the same. Five violins don't sound like one violin, five times as loud. Each is slightly out of tune with the others, starts at a slightly different moment, and wanders by itself, and the blur is the sound of a section. That's what `players` does, and why turning a `gain` up can't.

All of it is drawn from the same streams as noise is, so it repeats too. The player who comes in a little late on the third note does it every time, until you change the variation.

## What else changes a sound

The same seed doesn't always mean the same sound.

- **Another rate is another sound.** At 44,100 samples a second, the same random numbers are spread over a different stretch of time, so noise from the same seed isn't the same noise.
- **The name of a class matters.** If you write an instrument with noise and rename it, its noise changes.
- **A new version of Foley can sound different.** Instruments get better, and a better one isn't the same. The seed gives the same random numbers, and the instrument can use them differently. If a sound has to stay as it is, keep the file, or keep the version, and [let a test watch it](../how-to/catch-a-change.md).
