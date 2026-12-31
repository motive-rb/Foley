<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Settings that move

A setting that can move takes a number, or any object with an `at` method that takes a time in seconds, as a Float, and returns an Integer or a Float.

| Setting | Counts | Time 0 is |
| - | - | - |
| `Filter#pitch` | Hertz | When the sound starts. In a strip's `filter`, when the mix starts |
| `Filter#q` | How sharp | As for `Filter#pitch` |
| `Horn#breath` | From 0 to 1 | When the note starts |
| `Horn#pitch` | Hertz | When the note starts |
| `Mouth#pitch` | Hertz | When the voice starts |
| `Play#gain`, the `gain:` of `Desk#play` | A factor | When the sound starts |
| `Play#pan`, the `pan:` of `Desk#play` | From -1 to 1 | When the sound starts |
| `Sound#shaped` | A factor | When the sound starts |
| `Strip#dips`, the `dips:` of `Desk#strip` | From 0 to 1 | When the mix starts |
| `Strip#gain`, the `gain:` of `Desk#strip` | A factor | When the mix starts |
| `Strip#share`, the `share:` of `Desk#strip` | From 0 to 1 | When the mix starts |

"When the sound starts" is its first sample, also when another moment of it is the one that lands.

`Mouth#pitch` and `Mouth#vowel` also take points: a Hash whose keys are times and whose values are what the voice is then, such as `{ 0.0 => 165.0, 0.9 => 110.0 }`. In between, the voice moves in a straight line.

Every other setting is a number, and stays what it is for the whole sound. So do a `Swish`'s and a `Scrape`'s filter `pitch`, but for the rise that they add themselves, which starts from wherever a moving pitch is.

## When Foley asks

- **How often:** every 5 milliseconds, from time 0. Between two answers, the setting moves in a straight line, so a jump takes 5 milliseconds.
- **How far:** up to 10 milliseconds past the end of the sound.
- **In which order:** any, and each time once for each rendering. Compute the number from the time alone, without remembering the last one.

## What's checked

An object without an `at` method raises `TypeError` where you give it. What `at` returns isn't checked, so a `nil` raises `NoMethodError` when you record.

## Objects that work

| Object | From | Moves |
| - | - | - |
| `Follower` | `Clip#following` | With how loud a clip is |
| `Tween`, `Fade`, `Dial`, and a channel of a `Track` | [DopeSheet](https://github.com/motive-rb/DopeSheet) | As you write it |
| A class of yours | | As you write it |

This one of yours goes in a straight line from one number to another:

```ruby
Ramp = Data.define(:from, :to, :start, :seconds) do
  def at(time) = from + ((to - from) * ((time - start) / seconds).clamp(0.0, 1.0))
end

Ramp.new(from: 0.0, to: 1.0, start: 2.0, seconds: 4.0).at(3.0) # => 0.25
```

Make it a `Data`, so that desks which have equal ones are equal.
