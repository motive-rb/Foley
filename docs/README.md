<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Foley documentation

Foley is a Ruby gem that makes sounds and mixes them. You describe a sound in code: its pitch, what it's made of, and how fast it dies away. Foley works out every sample, and gives you the bytes of a WAVE file.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

partials = [Foley::Partial.new(1.0, 0.5), Foley::Partial.new(2.76, 0.25), Foley::Partial.new(5.4, 0.12)]
chime = Foley::Bell.new(pitch: 880.0, partials:, ring: 1.5, damping: 0.5, attack: 0.002, length: 5.0)

take = Foley::Take.new(rate: 48_000, seed: 42)
clip = Foley::Clip.record(chime, take)
File.binwrite("chime.wav", Foley::Wave.new([clip], rate: 48_000, peak: -1.0).encoded)
```
<!-- SPDX-SnippetEnd -->

This program writes `chime.wav`, 5 seconds of a chime. Run it again, and the file is the same, byte for byte. Change `pitch`, and the chime is higher or lower, and nothing else about it is different.

To install Foley, run `gem install foley`. It needs Ruby 4.0 or later, and no other gem.

## Where to start

- **[Tutorials](tutorials/README.md)** are lessons. Start here if you haven't used Foley. The first one makes a drumbeat with a bass line, and you don't have to know anything about audio.
- **[How-to guides](how-to/README.md)** are for a job that you have, such as making a sound effect, landing it on a cue, or getting rid of a click.
- **[Reference](reference/README.md)** is for looking things up: every class and method, every instrument, and what each number counts.
- **[Explanation](explanation/README.md)** is about why Foley works as it does, and what makes a sound sound like something.

## What Foley leaves to you

- **Playing the sound.** Foley writes a file, or gives you the samples. A media player, a game, or a video editor plays them.
- **Reading sound files.** Another gem can read a recording, and Foley can mix its samples.
- **Speech.** Foley's voices sing vowels and growl. They can't say words.

## Versions

On GitHub, these pages describe the code beside them, which can be ahead of the newest release. To read about the release that you have, choose it at [foley.setdef.com/docs](https://foley.setdef.com/docs/).

## Help

Ask a question on [the forum](https://forum.setdef.com/c/motive). If something in these pages is wrong or missing, or Foley doesn't do what they say, [open an issue](https://github.com/motive-rb/Foley/issues). Report a security problem [in private](../SECURITY.md).

## License

Copy any example in these pages into your project without giving credit: the examples are under MIT-0. The rest of the text is under [CC BY-SA 4.0](../LICENSES/CC-BY-SA-4.0.txt), and Foley is under the [GNU Affero General Public License](../LICENSES/AGPL-3.0-or-later.txt), version 3 or later.
