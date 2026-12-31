<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Time and cues

When does a sound happen? It seems like a question with a simple answer, until you try to put a sound under a picture. This page is about the difference between when a sound starts and when it's heard to happen, and about the two clocks that run in every mix.

## The start isn't the moment

Clap your hands. The sound starts as your palms meet, and that's also when you hear the clap. For a clap, the start and the moment are the same.

Now think of scissors. They scrape for a tenth of a second, and then they snip. If an animator tells you that the scissors close at 3.5 seconds, they mean the snip. Put the start of the sound at 3.5, and the snip is late, and anyone can see it.

Editors who cut sound to picture deal with this by eye: they slide the clip until its peak lines up with the frame. It works until something changes. Make the scrape longer, and the snip moves, and you slide it again.

## Landing

In Foley, you can [say which moment of a sound matters](../how-to/land-on-a-cue.md). `landing(0.1)` means that a tenth of a second in is the point. From then on, the desk's `at` is about that moment, and the sound starts however much earlier it has to.

What makes this useful is that the sound keeps its moment. Filter the scissors, lay a click over them, record them to a clip, and it's still the snip that lands. The knowledge is in the sound, where someone who knows about scissors put it, and not in the score, where someone else would have to remember it.

The moment counts too when two sounds are laid over each other. Without a moment, they start together. If one has a moment, they land together, because that's nearly always what you meant.

Musicians will recognize this. A bow takes time to get a string going, so a good player starts a little before the beat, and the note arrives on it.

## Two clocks

A setting that moves has a number for each time, so it matters where time 0 is. There are two answers, and Foley uses each where it makes sense. The reference has [a table of which setting goes by which](../reference/settings-that-move.md).

**A sound's clock starts when the sound does.** A gong that swells and fades does so in its own time, whether it's struck at 2 seconds or at 40. So whatever is part of one sound goes by this clock: its pitch, a filter around it, and the gain and the pan of its play.

**A mix's clock starts when the mix does.** When the scene moves indoors at 12 seconds, the street gets quiet at 12 seconds, whichever car happens to be passing. So whatever is part of a strip goes by this one.

If you mix them up, nothing fails. A fade that you meant for 12 seconds into the mix, given to a play, waits for that sound to be 12 seconds old, and most sounds never are. When something that moves seems to do nothing, ask which clock it's on.

They meet in one place. When a strip follows the loudness of another sound, as music does [under a voice](../how-to/make-way-for-a-sound.md#follow-a-voice), the strip is on the mix's clock, and a recording of the voice is on the voice's. That's why the recording has to be delayed to where the voice plays.

## How fine time is

A sound starts on a sample, so to the nearest 0.00002 seconds at 48,000 samples a second. Nobody can hear that. People begin to notice that a sound doesn't fit a picture at around 0.05 seconds early, or 0.13 late. They forgive a late sound more easily than an early one, perhaps because in the world, sound is always a little behind light.

Settings that move are coarser. Foley asks them for a number every 5 milliseconds, and draws a straight line between. That's fine enough for anything that a hand could do with a fader, and it has a side effect that's more useful than exactness. A gain that jumps from 0 to 1 between two samples makes a click, and one that takes 5 milliseconds doesn't.

## The edges of a mix

A mix has a beginning and an end, and sounds don't always fit. When a sound would have to start before 0 to land where you asked, what comes before is cut off, and the rest is on time. When a sound goes on past the end, it's cut off there.

Foley could have moved such sounds, or raised an error. But a late start is the kind of thing that you'd never find by listening, and a scene that opens in the middle of a whoosh is often what a director asks for.
