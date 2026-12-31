<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# What a sound is made of

Drop a coin on a table, and you know that it's a coin. You know that it's small and metal, that the table is wood, and that nobody caught it. All of that came through the air as one thing that changes over time: pressure, which goes up and down thousands of times a second. This page is about what's in there, and how to get from a thing in the world to a description that sounds like it.

## Four questions

Whoever makes a sound from nothing answers the same few questions, whether they use Foley, a synthesizer, or a sheet of tin.

**What repeats?** If something in a sound repeats at a steady rate, you hear a pitch. A guitar string that swings 110 times a second is the A below the A below middle C. If nothing repeats, you hear noise: wind, a snare drum's rattle, an "s".

Most things are some of each. The skin of a drum repeats for a moment, and the stick on the skin doesn't. That's why Foley's [`Hit`](https://foley.setdef.com/docs/latest/Foley/Hit.html) has a `noise` and a `tone`, and why so many recipes lay a burst of noise over something with a pitch.

**What else is in it?** A string doesn't only swing as a whole. It also swings in halves, in thirds, and in quarters, all at once, and each adds a tone at 2, 3, and 4 times the pitch. These tones are the sound's partials, and how loud each one is makes much of the difference between a flute and a trumpet that play the same note.

In a string or a pipe, the partials are whole multiples of the pitch, so they blend into one note, and are called harmonics. In a bell, a plate, or a bar of metal, they aren't. The chime on [the front page of these docs](../README.md) has partials at 1, 2.76, and 5.4 times its pitch, which are those of a metal bar that's free at both ends. Your ear can't fold those into one note, and it hears metal.

**How does it start?** You can tell more from the first hundredth of a second than from all that follows. Take the start off a recording of a piano, and people are no longer sure that it's a piano. A hard thing hitting a hard thing starts at once, with a click of high noise. A soft thing starts softly. A bow or a breath takes a tenth of a second to get a note going.

**How does it end?** If something was struck or plucked, it loses energy from the start, and it fades by the same share in each moment. That's an exponential fall, and it's what `ring`, `fall`, and `decay` all describe. If someone goes on putting energy in, with a bow, with breath, or with a motor, the sound lasts until they stop.

There's a detail in the fall that does a lot of the work. High tones die sooner than low ones, in almost everything. A struck bell is bright, and then mellow, and then only a hum. When every partial fades alike, the result sounds like a machine doing an impression of a bell.

## Size, material, and force

You heard three things in that coin, and each is somewhere in the numbers.

- **Size is pitch.** Large things swing slowly. Lower every frequency in a description, and lengthen it, and the thing gets larger. The same is true of a room, and of a mouth.
- **Material is how long it rings, and how brightly.** Metal and glass ring for seconds. Wood is over in a few hundredths of one. Cloth and skin swallow high tones and hardly ring at all. Between wood and metal, the pitch can stay the same, and only the ring changes.
- **Force is brightness as much as loudness.** Hit something harder, and its high tones grow more than its low ones. A recording of a loud drum, turned down, still sounds like a drum that was hit hard, far away. Foley's [`Horn`](https://foley.setdef.com/docs/latest/Foley/Horn.html) works this way: its `breath` makes a note louder and brighter together, because turning up a gain alone sounds like a volume knob, and not like a player.

## Five ways to start

So there's more than one way to describe a sound. Foley has five, and which one fits depends on the thing. (The [table of instruments](../reference/instruments.md) goes by the results instead.)

- **Tones that you add up.** Say which tones there are, how loud each one is, and how soon they fade. That suits whatever rings: [`Bell`](https://foley.setdef.com/docs/latest/Foley/Bell.html) and [`Metal`](https://foley.setdef.com/docs/latest/Foley/Metal.html). You control everything, and have to say everything.
- **Noise that you shape.** Start with every pitch at once, take away what doesn't belong, and give what's left a rise and a fall. That suits whatever hisses, rubs, or bursts: [`Air`](https://foley.setdef.com/docs/latest/Foley/Air.html), [`Burst`](https://foley.setdef.com/docs/latest/Foley/Burst.html), [`Slide`](https://foley.setdef.com/docs/latest/Foley/Slide.html), [`Swish`](https://foley.setdef.com/docs/latest/Foley/Swish.html). A few numbers get you a long way, because nobody hears the details of noise.
- **Something that acts by itself.** Describe a string, a player, or a throat, and let the tones follow. [`Twang`](https://foley.setdef.com/docs/latest/Foley/Twang.html), `Horn`, and [`Mouth`](https://foley.setdef.com/docs/latest/Foley/Mouth.html) work this way. You get what's hard to write by hand, such as the way that each tone of a string fades in a time of its own.
- **Sounds put together.** A door that shuts is a creak, and then a slam, and a slam is a thud and a crack. Most sounds in the world are several, and most of the work is in finding out which.
- **A recording.** Some sounds are too particular to describe. Foley [mixes samples from anywhere](../how-to/use-a-recording.md).

People new to this tend to look for one instrument with the right numbers. It's more often two or three plain ones, laid over each other, as in most of [the recipes](../how-to/make-sound-effects.md).

## What sounds right

The person who puts footsteps and doors into a film is called a Foley artist, after Jack Foley, who did it at Universal in the 1920s. People who do it learn something odd early on: the real sound is often the wrong one. Horses are coconut shells. A broken bone is a stalk of celery. A punch is a cabbage and a leather glove.

An audience doesn't check a sound against the world. They check it against what they see, and against what they expect. So if your thunder is noise through a filter, and it makes someone look up, it's thunder. Judge with your ears, and in the scene, rather than by whether the description is true.
