# 2026-12-02-2

The sixth version: everything rendered again by the engine as it is
later the same day. *Nebula* changed, in its first part and its last.
The ten other files did not. Nothing is longer or shorter than it was.

| File | Length | What |
| --- | --- | --- |
| `Attic.flac` | 3:55 | a lofi piece with a written form |
| `Blazing-Rides.flac` | 6:23 | a piece in four parts, for brass, strings and timpani |
| `Chapel.flac` | 8:00 | loops for recorded instruments |
| `Cloister.flac` | 8:00 | loops |
| `Lantern.flac` | 2:18 | built on a synthesiser arpeggio |
| `Mirage.flac` | 8:23 | in a scale the six modes do not hold |
| `Nebula-binaural.flac` | 32:37 | the album, for headphones |
| `Nebula.flac` | 32:37 | the album, for loudspeakers |
| `Shore.flac` | 8:54 | ambient loops meeting a small rhythm |
| `Solstice-binaural.flac` | 18:09 | the same, for headphones |
| `Solstice.flac` | 18:09 | a mini album, for loudspeakers |
| `Tide.flac` | 3:09 | for the arpeggiator, written not to repeat |

All are 48 kHz, 16 bits, stereo, seed 1, with no finishing: the level is
the engine's own.

## What changed since version 2026-12-02

All 12 files were rendered for this version.

### Nebula

`Nebula.flac` and `Nebula-binaural.flac` do not sound as the published
ones did. The times below are read from the loudspeaker render, set
against the fifth version's sample by sample.

The album differs in two stretches, from 1:13 to 3:21 and from 28:09 to
its end, and is the fifth version to the sample everywhere else. Two of
its eight parts changed, and the six between are as they were. Over each
stretch the album is as loud as it was to a tenth of a decibel, and its
highest peak is where it was, at 0.69 of full scale.

In the first part:

- The theme is played at three strengths. It had one accent in sixteen
  bars. Now a phrase leans on its highest note, lets its short note pass
  softly and comes to rest softly, and the second time through the
  weight goes to the notes the melody climbs to. Chosen by ear among
  sketches of the theme, then heard on an excerpt of the part and kept.
- Under the theme the sequence answers the melody. It was the album's
  pulse, eight eighth notes in every bar. Now it keeps to the beats in a
  bar where the melody moves, and plays the pulse whole in a bar where
  the melody holds. Chosen by ear among three sketches, then heard on an
  excerpt of the part, as it was and then as it is, and kept.

In the last part:

- Its cradle song is a fourth higher, note for note. Two of its phrases
  had an F where the song of the sixth part, a fourth higher, has an E.
  Found by a count of the notes, not by ear; the author then chose the E
  by ear, on an excerpt of the section as it was and as it is.
- The drums of the return say where a phrase ends, as those of the first
  part do, and the bass drum lands on the first beat of the fade after
  it. Asked for by the author, then heard on an excerpt and kept.
- The return sings the theme at the same three strengths as the first
  part. Asked for by the author, and not heard in its place.
- Under that theme the sequence answers the melody, as in the first
  part. Asked for by the author, then heard on an excerpt, as it was and
  then as it is, and kept.

The author listened to the album rendered again on 2026-12-02, with the
first part and the return as they now are, found it rather better and
asked for nothing more. Which of the two renders that was, for
loudspeakers or for headphones, and whether it was heard to its end, was
not said; nor whether the cradle song had its E in it yet.

The excerpts were heard with the engine as it was on the day of each
choice, and not from the files published here. The render for headphones
was not set against the fifth version's: it is known only to differ.

### The ten other files

These came out as they were, to the sample. They are the files of
version 2026-12-02, to the bit:

- `Solstice.flac`
- `Solstice-binaural.flac`
- `Attic.flac`
- `Blazing-Rides.flac`
- `Chapel.flac`
- `Cloister.flac`
- `Lantern.flac`
- `Mirage.flac`
- `Shore.flac`
- `Tide.flac`

## How it was made

By `release.sh` of this repository as it is at this version, which holds
the commands, with the engine at commit
`3877b424150be994514dd24f2f48aca4343572f1` of
<https://github.com/TracelineStudio/traceline-score>
and the general bank built from the recipe of that commit.

The checksums in `SHA256SUMS` are those of the FLAC files, tags included.
