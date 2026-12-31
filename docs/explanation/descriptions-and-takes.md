<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Descriptions and takes

Most audio programs are built around time that passes. You press play, sound comes out, and you turn knobs while it does. Foley is built around something that holds still. This page is about why, and what follows from it.

## A sound is a value

`Foley::Kick.new(pitch: 48.0, …)` doesn't make a sound. It makes an object with five numbers in it, which can't be changed. You could print it, compare it with another, use it as a key in a Hash, or keep it in a file. It's closer to a score than to a performance.

Everything up to the last step is like that. A filter around a sound is a value with a sound and a filter in it. A desk is a value with a list of plays. `desk.play(…)` can't add to the desk, so it returns another one, just as `1 + 2` doesn't change the 1.

That's the thing that trips people up. Write `desk.play(:kick, kick, at: 0)` alone on a line, and nothing has happened. It would be friendlier if it did. But then a desk would be something that changes, and you'd have to ask who changed it, and when, every time that a mix didn't sound right.

What you get for it is this. You can hold two versions of a mix at once and ask what's different between them. You can take a desk with half its strips from one with all of them, without spoiling the whole. A sound can be played in ten places, and nothing that you do with one play reaches the others. And when you change a number and render again, that number is the only reason for what you hear.

## A take is a performance

To get samples, you need two facts that the description doesn't have: how many samples there are in a second, and what the chance in it comes out as. Those two, a rate and [a seed](seeds-and-variations.md), are a [`Take`](https://foley.setdef.com/docs/latest/Foley/Take.html).

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```mermaid
flowchart LR
    I[Instruments] --> D[Desk]
    D -->|record, in a Take| C[Clips]
    C -->|measure| L[Level]
    C -->|encoded| W[Bytes of a WAVE file]
```
<!-- SPDX-SnippetEnd -->

On the left of `record`, there are only descriptions, which take hardly any time to make. On the right, there are samples, and that's where the work is. A program that seems slow is slow there, at recording or at measuring, which is where [to look for speed](../how-to/render-faster.md).

Keeping the two apart means that a description can be rendered in more than one way: at a low rate while you're trying things, and at a high one when you're done, or with ten seeds, to choose the best rain.

## A voice is what's in between

While a sound is rendered, something has to remember where it is: how far a string has swung, or what went through the filter last. A description can't, since the same kick may be playing in five places. So Foley makes a voice from it, which remembers, and which is thrown away at the end. You only meet a [`Voice`](https://foley.setdef.com/docs/latest/Foley/Voice.html) when you [write a sound that needs one](../how-to/write-an-instrument.md#remember-what-came-before).

How long a voice lasts is settled before it starts. This is why every sound in Foley has an end, the wind included, and why a filtered sound stops when the sound does, though a filter might ring on a little.

## Why Foley doesn't play aloud

A gem that plays sound has to talk to a sound card, which is different on every system, and it has to be on time, always, whatever else the computer is doing. Ruby pauses now and then to free memory, and a pause of a hundredth of a second is a click that everyone hears.

A gem that makes a file has neither problem. It can take as long as it needs, on any machine, one without speakers included. The programs that play sound are good at it already: media players, game engines, video editors. Foley leaves that to them, and leaves *when* a sound plays to the program that you're writing.

The price is that Foley isn't an instrument that you can jam on. You change a number, wait a moment, and listen, the way that you'd work on code. If you want to play live, a synthesizer or a live-coding environment such as Sonic Pi is the better tool.

## Why it's written in Ruby alone

Ruby isn't what most people would choose for this. A synthesizer in C renders the same sound in far less time.

But a description in Ruby can use all of Ruby. A melody is an Array, a drum pattern is a loop, and an instrument is a class with a `length` and a `level`. If Foley's instruments were in C, then yours, in Ruby, would be the slow ones, and you couldn't open one of Foley's to see how it's done. Here they're all the same kind of thing. Foley also installs anywhere that Ruby runs, with nothing to compile.

Whether that's a good trade depends on you. For a minute of music, rendered now and then, you wait about a minute. For an hour of an orchestra, it's the wrong tool.
