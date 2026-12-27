# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.3] - 2026-12-27

### Fixed

- `Foley::Wave` with a `peak:` keeps the shape of a mix louder than full scale, and puts its loudest sample on the peak. It cut the levels past full scale flat before it turned them down, so the sound was distorted and too quiet. `Foley::Pcm#pack` likewise applies its gain before it cuts.
- `Foley::Wave` with a `peak:` above 0 cuts what goes past full scale. Those samples came out wrong, many with the opposite sign.
- `Foley::Wave` writes a silent mix with a `peak:` as silence. It raised `FloatDomainError`.

## [0.1.2] - 2026-12-27

### Fixed

- `Foley::Track#add` and `Foley::Clip.mix` drop whatever part of a sound lands before the start of a mix. A sound added at a negative sample was heard at the end of the mix, or raised an error.

## [0.1.1] - 2026-12-27

### Changed

- The gem's homepage is <https://github.com/motive-rb/Foley>.

## [0.1.0] - 2026-12-22

### Added

- `Foley::Take`: a sample rate and a seeded stream of random numbers, so that the same sounds, rendered in the same order, give the same samples.
- `Foley::Clip`: recorded samples that you can fade, scale, normalize, and mix with other clips.
- `Foley::Track`: a mono or stereo mix, with a `Foley::Fader` for each sound's gain and equal-power pan.
- `Foley::Wave`: 16-bit WAVE files, scaled to a peak in decibels if you ask.
- `Foley::Tone`: a sine, triangle, square, or noise that glides between two frequencies.
- A band's instruments: `Foley::Kick`, `Foley::Hit` (a snare drum or a key's click), `Foley::Hat`, `Foley::Crash`, `Foley::Bass`, `Foley::Pluck`, `Foley::Pad`, and `Foley::Bell`, with `Foley::Partial` for overtones and `Foley.hertz` for a MIDI note's frequency.
- Instruments for impacts and movement: `Foley::Burst`, `Foley::Puff`, `Foley::Slide`, `Foley::Swish`, and `Foley::Scrape`, made of filtered noise, and `Foley::Thump` and `Foley::Metal`, made of sines.
- `Foley::Filter`: the lowpass, highpass, and bandpass filters of Robert Bristow-Johnson's Audio EQ Cookbook.
- `Foley::Room`: a stereo reverb.
- `Foley::Master` and `Foley::Clip#mastered`: a fade in, a fade out, and a soft clip for a finished mix.

[Unreleased]: https://github.com/motive-rb/Foley/compare/v0.1.3...HEAD
[0.1.3]: https://github.com/motive-rb/Foley/releases/tag/v0.1.3
[0.1.2]: https://github.com/motive-rb/Foley/releases/tag/v0.1.2
[0.1.1]: https://github.com/motive-rb/Foley/releases/tag/v0.1.1
[0.1.0]: https://github.com/motive-rb/Foley/releases/tag/v0.1.0
