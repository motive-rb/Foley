<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Settings that move

[How to change a sound while it plays](../how-to/change-a-sound-while-it-plays.md) puts these to use.

A setting that can move takes a number, or any object with an `at` method that takes a time in seconds, as a Float, and returns an Integer or a Float.

| Setting | Counts | Time 0 is |
| - | - | - |
| [`Filter#pitch`](https://foley.setdef.com/docs/latest/Foley/Filter.html#attribute-i-pitch) | Hertz | When the sound starts. In a strip's `filter`, when the mix starts |
| [`Filter#q`](https://foley.setdef.com/docs/latest/Foley/Filter.html#attribute-i-q) | How sharp | As for `Filter#pitch` |
| [`Horn#breath`](https://foley.setdef.com/docs/latest/Foley/Horn.html#attribute-i-breath) | From 0 to 1 | When the note starts |
| [`Horn#pitch`](https://foley.setdef.com/docs/latest/Foley/Horn.html#attribute-i-pitch) | Hertz | When the note starts |
| [`Mouth#pitch`](https://foley.setdef.com/docs/latest/Foley/Mouth.html#attribute-i-pitch) | Hertz | When the voice starts |
| [`Play#gain`](https://foley.setdef.com/docs/latest/Foley/Play.html#attribute-i-gain), the `gain:` of [`Desk#play`](https://foley.setdef.com/docs/latest/Foley/Desk.html#method-i-play) | A factor | When the sound starts |
| [`Play#pan`](https://foley.setdef.com/docs/latest/Foley/Play.html#attribute-i-pan), the `pan:` of `Desk#play` | From -1 to 1 | When the sound starts |
| [`Sound#shaped`](https://foley.setdef.com/docs/latest/Foley/Sound.html#method-i-shaped) | A factor | When the sound starts |
| [`Strip#dips`](https://foley.setdef.com/docs/latest/Foley/Strip.html#attribute-i-dips), the `dips:` of [`Desk#strip`](https://foley.setdef.com/docs/latest/Foley/Desk.html#method-i-strip) | From 0 to 1 | When the mix starts |
| [`Strip#gain`](https://foley.setdef.com/docs/latest/Foley/Strip.html#attribute-i-gain), the `gain:` of `Desk#strip` | A factor | When the mix starts |
| [`Strip#share`](https://foley.setdef.com/docs/latest/Foley/Strip.html#attribute-i-share), the `share:` of `Desk#strip` | From 0 to 1 | When the mix starts |

"When the sound starts" is its first sample, also when [another moment of it is the one that lands](../explanation/time-and-cues.md#landing).

`Mouth#pitch` and [`Mouth#vowel`](https://foley.setdef.com/docs/latest/Foley/Mouth.html#attribute-i-vowel) also take points: a Hash whose keys are times and whose values are what the voice is then, such as `{ 0.0 => 165.0, 0.9 => 110.0 }`. In between, the voice moves in a straight line.

Every other setting is a number, and stays what it is for the whole sound.

The filter inside a `Burst`, a `Puff`, a `Slide`, a [`Swish`](https://foley.setdef.com/docs/latest/Foley/Swish.html), or a [`Scrape`](https://foley.setdef.com/docs/latest/Foley/Scrape.html) can move, as any `Filter` can. A `Swish` and a `Scrape` add their rise to wherever its pitch is.

## When Foley asks

- **How often:** every 5 milliseconds, from time 0. Between two answers, the setting moves in a straight line, so a jump takes 5 milliseconds.
- **How far:** up to 10 milliseconds past the end of the sound.
- **In which order:** any, and each time once for each rendering. Compute the number from the time alone, without remembering the last one.

## What's checked

An object without an `at` method raises `TypeError` where you give it. What `at` returns is only used when you record, and a wrong one raises an error then, which can be about something else. A `nil` raises `NoMethodError`.

## Objects that work

| Object | From | Moves |
| - | - | - |
| [`Follower`](https://foley.setdef.com/docs/latest/Foley/Follower.html) | [`Clip#following`](https://foley.setdef.com/docs/latest/Foley/Clip.html#method-i-following) | With how loud a clip is |
| `Tween`, `Fade`, `Dial`, and a channel of a `Track` | [DopeSheet](https://github.com/motive-rb/DopeSheet) | As you write it |
| A class of yours | | As you write it |

This one of yours goes in a straight line from one number to another:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
Ramp = Data.define(:from, :to, :start, :seconds) do
  def at(time) = from + ((to - from) * ((time - start) / seconds).clamp(0.0, 1.0))
end

Ramp.new(from: 0.0, to: 1.0, start: 2.0, seconds: 4.0).at(3.0) # => 0.25
```
<!-- SPDX-SnippetEnd -->

Make it a `Data`, so that desks which have equal ones are equal.
