<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Foley

Sound effects, voices, and music, written in Ruby.

[![Gem](https://img.shields.io/gem/v/foley?color=5B3FA8)](https://rubygems.org/gems/foley) [![Tests](https://img.shields.io/github/actions/workflow/status/motive-rb/Foley/checks.yml?branch=trunk&label=tests)](https://github.com/motive-rb/Foley/actions/workflows/checks.yml?query=branch%3Atrunk) [![Downloads](https://img.shields.io/gem/dt/foley?color=5B3FA8)](https://rubygems.org/gems/foley) [![License: AGPL-3.0-or-later](https://img.shields.io/badge/license-AGPL--3.0--or--later-5B3FA8)](#license) [![Dependencies: 0](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Frubygems.org%2Fapi%2Fv1%2Fgems%2Ffoley.json&query=%24.dependencies.runtime.length&label=dependencies&color=5B3FA8)](#installation)  
[![Ruby 4.0 or later](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2Fmotive-rb%2FFoley%2Ftrunk%2Ffoley.gemspec&search=required_ruby_version%20%3D%20%22%3E%3D%20%28.*%29%22&replace=%241%2B&label=Ruby&color=CC342D&logo=ruby&logoColor=white)](#compatibility) [![Platforms: Linux, macOS, Windows](https://img.shields.io/badge/platforms-Linux%20%7C%20macOS%20%7C%20Windows-5B3FA8)](#compatibility) [![Docs](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Ffoley.setdef.com%2Fdocs%2Fllms.txt&search=v%5Cd%2B%5C.%5Cd%2B%5C.%5Cd%2B&label=docs&color=1d4ed8&logo=readthedocs&logoColor=white)](https://foley.setdef.com/docs/) [![For agents: llms.txt](https://img.shields.io/badge/for%20agents-llms.txt-6d28d9?logo=markdown&logoColor=white)](https://foley.setdef.com/docs/llms.txt)  
[![Forum: Discussion](https://img.shields.io/badge/forum-discussion-5865F2.svg?logo=discourse)](https://forum.setdef.com/tags/c/motive/22/discussion) [![Forum: Bug Reports](https://img.shields.io/badge/forum-bug_reports-4954d5.svg?logo=discourse)](https://forum.setdef.com/tags/c/motive/22/bug) [![Forum: Announcements](https://img.shields.io/badge/forum-announcements-3b44ac.svg?logo=discourse)](https://forum.setdef.com/tags/c/motive/22/announcement) [![Certified Shovelware](https://justin.searls.co/img/shovelware.svg)](https://justin.searls.co/shovelware/)

When your game, app, or video needs a sound, you can search for a recording or learn an audio program. Either way, you end up with a file, and to change the sound, you go back to where it came from. Foley is a gem for [Ruby](https://www.ruby-lang.org/) developers who'd sooner write the sound. Describe a laser, a door, or a bass line in a few lines of Ruby, and you get a sound file. When it isn't right, change a number and run your program again. You can start even if you've never worked with sound.

## How Foley compares

- **The exact sound you want.** On [Freesound](https://freesound.org/), you search until somebody else's door is close enough, and you often owe its author credit. With Foley, you make the door, you decide how heavy it is and how much it creaks, and it's yours to sell.
- **More than bleeps.** [jsfxr](https://sfxr.me/) makes 8-bit effects. Foley makes those, and footsteps, thunder, guitars, horns, and a voice that sings, and puts them all in a room that echoes.
- **Players who breathe.** [RubyDSP](https://github.com/cichrrad/rubyDSP) gives you sine, square, and sawtooth waves, and white noise. Foley gives you a horn section: each player comes in at a slightly different moment and drifts a little out of tune, with breath in the note.
- **A build step, not a performance.** With [Sonic Pi](https://sonic-pi.net/), you press Record and wait while your music plays. With Foley, `rake` writes your sound files, on your computer or on a CI server without speakers.
- **The same file, byte for byte.** The same code makes the same file every time, on Linux, macOS, and Windows. Change one sound in a mix, and the samples of all the others stay the same.

## A first sound

This six-line program makes the sound of a laser. With Foley [installed](#installation), save it as `laser.rb`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "foley"

laser = Foley::Tone.new(wave: :square, from: 1600, to: 100, length: 0.3, attack: 0.002)

take = Foley::Take.new(rate: 48_000, seed: 42)
clip = Foley::Clip.record(laser, take)
File.binwrite("laser.wav", Foley::Wave.new([clip], rate: 48_000).encoded)
puts "laser.wav: #{take.time(clip.size)} seconds"
```
<!-- SPDX-SnippetEnd -->

Run `ruby laser.rb`, and it writes `laser.wav` beside your program and prints:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
laser.wav: 0.3 seconds
```
<!-- SPDX-SnippetEnd -->

Open the file, and you hear a buzz that falls from high to low. To make it a power-up instead, change `to: 100` to `to: 4000` and run the program again.

The line that starts with `laser =` describes the whole sound. Its `wave` is the kind of tone, and `:square` is the one that buzzes. It starts at the pitch `from` and ends at the pitch `to`, both in hertz, where a larger number is a higher note. It lasts `length` seconds, and takes `attack` seconds to reach its loudest. The lines after it turn the description into a file, and you can leave their settings, `rate` and `seed`, as they are.

## Compatibility

| | Works with |
| - | - |
| Your language | [Ruby](https://www.ruby-lang.org/) 4.0 or later |
| Your computer | [Linux](https://www.kernel.org/), [macOS](https://www.apple.com/os/macos/), or [Windows](https://www.microsoft.com/windows) |
| Your sound files | WAVE (`.wav`), 16-bit, in mono, in stereo, or with more channels |

To hear a sound, open its file in a media player, or play it from your game or app: Foley doesn't play sounds. To put a recording in a mix, [read it with another gem](docs/how-to/use-a-recording.md) first, since Foley can't read sound files. Its voices sing vowels and growl, and can't say words. A mix of many long notes can take longer to make than to play, and [How to render faster](docs/how-to/render-faster.md) has ways to shorten the wait.

## Installation

In your project's folder, add Foley to the `Gemfile` with [Bundler](https://bundler.io/):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
bundle add foley
```
<!-- SPDX-SnippetEnd -->

For a script that isn't in a project, install the gem by itself:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
gem install foley
```
<!-- SPDX-SnippetEnd -->

Either way, Foley is the only gem that you get.

## Usage

### Get a sound right

Start from the nearest of [the recipes for common sound effects](docs/how-to/make-sound-effects.md), such as a coin, a footstep, or thunder. Then change one number at a time, and listen after each change. [How to hear a sound while you work on it](docs/how-to/hear-a-sound.md) has one command that makes the file and plays it.

### Put sounds together

To make two lasers answer each other, the first on the left and the second on the right, add these lines to the end of `laser.rb`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
duel = Foley::Desk.new(seconds: 1)
  .play(:lasers, laser, at: 0, pan: -1)
  .play(:lasers, laser.with(from: 1200), at: 0.5, pan: 1, gain: 0.7)
File.binwrite("duel.wav", Foley::Wave.new(duel.record(take), rate: 48_000).encoded)
```
<!-- SPDX-SnippetEnd -->

Run the program again, and it also writes `duel.wav`. A `Desk` mixes sounds into one file that lasts `seconds`. Each sound starts `at` a time in seconds. Two settings are optional: `pan` is its place, from -1 on the left to 1 on the right, and `gain` is how loud it is, where 1 leaves it as it was. `with` copies a sound and changes the settings that you name, so the second laser starts lower. `:lasers` is a name that you choose for sounds that belong together, so that you can turn them up or down as one.

[Make a beat](docs/tutorials/make-a-beat.md) goes on from here, to drums and a bass line in a room.

### Add the sounds to your project

Make the files before you package your program, and ship only the files. Then the program runs without Foley, whatever language it's written in. [How to use sounds in a game or an app](docs/how-to/use-sounds-in-a-program.md) has a `Rakefile` for your project's folder. Run [Rake](https://ruby.github.io/rake/) there, and it makes the files again if you've changed a sound.

### Upgrade

Read [the changelog](CHANGELOG.md), run `bundle update foley`, and listen to your sounds again, since a later version can change how an instrument sounds. If you have many sounds, [a test can tell you which ones changed](docs/how-to/catch-a-change.md).

## Documentation

- [Tutorials](docs/tutorials/README.md): two lessons for people who are new to audio. In the first you make a beat, and in the second you put sound to a scene.
- [How-to guides](docs/how-to/README.md): one job each, such as writing a tune, making a voice, or bringing a mix to the loudness that a streaming service asks for.
- [Reference](docs/reference/README.md): which instrument makes which sound, what each number counts, and what other audio programs call the same things.
- [API reference](https://foley.setdef.com/docs/latest/Foley.html): every class and method, with its types, its defaults, and the errors that it raises.
- [Explanation](docs/explanation/README.md): what a sound is made of, and the ideas that Foley is built on.
- [Changelog](CHANGELOG.md): what's different for you in each release.

The guides in this repository match its newest code. For the release that you have, choose its version at [foley.setdef.com/docs](https://foley.setdef.com/docs/).

## Help and bug reports

Ask questions and report bugs on [the forum](https://forum.setdef.com/c/motive). For a bug, include your versions of Foley and [Ruby](https://www.ruby-lang.org/), your operating system, and a short script that shows the problem. Report a security problem in private, as [the security policy](SECURITY.md) describes.

## Contributing

[CONTRIBUTING.md](CONTRIBUTING.md) has the rules for everyone who changes Foley, people and AI agents alike: tests, commits, code, and documentation.

## License

You can sell the sounds that you make with Foley, or a game that has them in it: Foley's license covers Foley, and not the sounds. That license is the [GNU Affero General Public License](LICENSE), version 3 or later. If you distribute a program with Foley itself inside, such as one that makes its sounds while it runs, you have to put that whole program under the same license.

You can copy the examples on this page and in the documentation without giving credit: they're under [MIT-0](LICENSES/MIT-0.txt). The rest of the text is under [CC BY-SA 4.0](LICENSES/CC-BY-SA-4.0.txt).

## How this was made

I use three words for how code and prose comes to exist. Code or prose I wrote, I typed by hand, with nothing generated. Code or prose I wrought, an AI agent generated while I iterated with it, and I reviewed every change before committing it, so I take responsibility for every diff. Code or prose I requested, an agent built with little or no review from me, in the style of a "dark factory."

Foley's code, tests, and documentation, this README included, were requested. In place of review, the project's rules require each change to pass tests that run every line and branch of the code, a type checker, linters, and limits on how complex the code can be. After each push, [GitHub Actions](https://docs.github.com/en/actions) also makes whole mixes on [Linux](https://www.kernel.org/), [macOS](https://www.apple.com/os/macos/), and [Windows](https://www.microsoft.com/windows), and fails when a sound isn't the one recorded before. [declare-ai.org](https://declare-ai.org/1.0.0/total.html).
