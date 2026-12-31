<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# WAVE files

[`Wave#encoded`](https://foley.setdef.com/docs/latest/Foley/Wave.html#method-i-encoded) returns the bytes of a WAVE file, as a String in the encoding `ASCII-8BIT`. Write it with `File.binwrite`.

> [!WARNING]
> `File.write` can damage the file on Windows, where Ruby turns each byte 10 into the bytes 13 and 10.

## Format

| Part | Value |
| - | - |
| Container | RIFF, `WAVE` |
| Samples | 16-bit integers, PCM, little-endian |
| Channels | One for each clip that you give, in order. For two, the left comes first. |
| Rate | The `rate` that you give |
| Header | 44 bytes: `RIFF`, `fmt `, and `data`, and no other chunks |

A file has 44 bytes, and 2 for each sample of each channel. A minute in stereo at 48,000 samples a second is 11.5 megabytes.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

clip = Foley::Clip.new([0.0, 1.0, -1.0, 0.5])
file = Foley::Wave.new([clip], rate: 48_000).encoded
file.bytesize                 # => 52
file.byteslice(44..).unpack("s<*") # => [0, 32767, -32767, 16384]
```
<!-- SPDX-SnippetEnd -->

## From levels to samples

1. The whole file is multiplied by one factor, if you give a `peak:` or a `loudest:`. Give one or neither.

   | Give | And this lands at that many decibels |
   | - | - |
   | `peak:` | The highest level that a player makes, as [`Level#peak`](https://foley.setdef.com/docs/latest/Foley/Level.html#method-i-peak) measures it |
   | `loudest:` | The loudest sample, as [`Clip#loudest`](https://foley.setdef.com/docs/latest/Foley/Clip.html#method-i-loudest) measures it |

2. What's past 1 or -1 is cut off there.
3. Each level is multiplied by 32,767, and rounded to the nearest whole number. Foley doesn't add dither.

## What stays the same

The same description, rate, and seed give the same bytes on every system, with one version of Foley. [A test can hold it to that](../how-to/catch-a-change.md).

## Limits

- **All the clips have to have the same length.** A [`Desk`](https://foley.setdef.com/docs/latest/Foley/Desk.html) returns two that do. With others, `encoded` raises `IndexError`.
- **Foley writes this format alone.** For 24 bits, or for another kind of file, hand a clip's `levels` to a library that writes it, or convert the file.
- **Foley doesn't read files.** Another gem can, and Foley can [mix what it reads](../how-to/use-a-recording.md).
