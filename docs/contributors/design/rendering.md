<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Rendering

How a description becomes samples.

## Descriptions, and what plays them

An instrument is a value. A desk compares it with others, `with` copies it, and it can play many times at once. So it can't remember anything while it sounds, such as a phase, what a filter heard last, or how far the noise has got. A second class does that, made anew for each rendering and named for the act: [`Thump`](../../../lib/foley/thump.rb) and [`Thumping`](../../../lib/foley/thumping.rb), `Swish` and `Swishing`, `Twang` and `Twanging`.

An instrument whose level depends only on the time, or on the time and one draw of noise, can do without a second class, because `Timed` and `Noisy` share theirs. Write a pair when a level depends on the levels before it, or when there's something to work out once for the whole sound, as [`Ringing`](../../../lib/foley/ringing.rb) does with the tones of a `Bell`.

## One level at a time

A sound made of other sounds asks each of them for one level, adds those up, and goes on to the next index. It would take less code to render each part to a clip and mix the clips. But a desk cuts sounds off, and it would then pay for every level that nobody hears.

This only works when the length of a sound is known before any of it is rendered, which explains three limits:

- A sound through a filter ends when the sound does, even if the filter still rings. How long it would ring depends on settings that can move.
- Every sound has an end, `Air` included. One without an end couldn't be followed by another, or played backward.
- Voices, and not descriptions, say where the next sound of a sequence starts and which sample lands. A clip has no length in seconds to work that out from.

`Voice#backward` is the exception, since it needs the last level first.

## Settings that move

An [`Automation`](../../../lib/foley/automation.rb) asks for what moves, and remembers each answer. Two parts that wrap the same setting separately ask for everything twice. So `smooth` wraps a strip once, before its left, its right, its filter, and its share of the room each take something from it. When you add a part that reads a setting, give it the smooth one.

A setting that's a number never gets an `Automation`, although the samples would be the same. `Movable#factor`, `Filter#tuning`, and `Channel#add` each have a shorter way for numbers, because most settings are numbers, and asking again for each sample would slow down every mix.

## A strip alone, and in the mix

A strip recorded alone sounds as it does in the mix, so all the strips recorded apart add up to the whole. That holds because everything that a desk does to sounds is linear: gains, dips, filters, and the room. It's also why one room can hear all the strips at once.

Something that isn't linear, such as a compressor or a soft clip, would break that on the whole mix, or on what goes to the room. Do it to the clips that come out of a desk, as `Clip#mastered` does.

## Where a mistake is caught

Whatever takes a sound, a filter, or a setting that can move checks it in its constructor. The backtrace then leads to the line with the mistake. Found while rendering, the same mistake would come from inside a recording of hundreds of plays, with nothing to say which. A check in the constructor also covers `with`, which a check in a method such as `Sound#through` wouldn't.

Only the strip that another dips `under` waits until the desk is recorded, since strips can be described in any order. [`Recording`](../../../lib/foley/recording.rb) checks it before it renders anything.
