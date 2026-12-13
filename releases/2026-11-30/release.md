# 2026-11-30

The fourth version: everything rendered again by the engine as it is a
day later. Six files changed and five did not. Nothing is longer or
shorter than it was.

| File | Length | What |
| --- | --- | --- |
| `Nebula.flac` | 32:37 | the album, for loudspeakers |
| `Nebula-binaural.flac` | 32:37 | the album, for headphones |
| `Solstice.flac` | 18:09 | a mini album, for loudspeakers |
| `Solstice-binaural.flac` | 18:09 | the same, for headphones |
| `Attic.flac` | 3:55 | a lofi piece with a written form |
| `Chapel.flac` | 8:00 | loops for recorded instruments |
| `Cloister.flac` | 8:00 | loops |
| `Lantern.flac` | 2:18 | built on a synthesiser arpeggio |
| `Mirage.flac` | 8:23 | in a scale the six modes do not hold |
| `Shore.flac` | 8:54 | ambient loops meeting a small rhythm |
| `Tide.flac` | 3:09 | for the arpeggiator, written not to repeat |

All are 48 kHz, 16 bits, stereo, seed 1, with no finishing: the level is
the engine's own.

## What changed since the third version

`Attic.flac`, `Chapel.flac`, `Cloister.flac`, `Lantern.flac` and
`Tide.flac` are the files of the third version, to the bit: their
checksums are the same. The text of *Attic* gained a word, `cut`, which
keeps the phrases of its band to their eight bars. In the two passes
published here it changes nothing: the render is the same to the sample.

The times below are read from the loudspeaker renders, each set against
the third version's, sample by sample.

### Nebula

The album differs in three stretches, from 0:02 to 3:20, from 8:44 to
13:33 and from 29:09 to its end, and is the third version to the sample
everywhere else. Three of its eight parts changed.

- The first part walks its four chords: its bass is a line where it kept
  to the root, and its strings hold the notes two chords share where one
  shape was moved from root to root. Its drums say where a phrase ends,
  where they were one bar played sixteen times. Each was chosen by ear,
  among sketches of the theme. Not heard: the same strings under the
  sections of that part that have no rhythm.
- In the third part, eleven notes of the loops are other notes: see *The
  loops*, below.
- The return of the last part takes the walk of the first, and the fade
  after it keeps the strings of that walk. That fade is the last thing
  the album plays, and its last chord has E at the top of the strings
  where it had C sharp. Asked for by the author, and not heard in their
  place.

### Solstice

The album is the third version to the sample for its first two minutes,
and for thirty-six seconds from 9:33. It differs everywhere else, from
2:06 to its end. Four things changed.

- Its two melodic lines are sent to a room that holds still. The room
  they had moves, and a long note fell and came back as it was held, as
  if played again. Heard by the author, who found the album much better
  as a whole; not heard side by side with what it was.
- Eighteen notes of the loops are other notes: see below.
- A note said twice running on a recorded instrument is let go at its own
  time, where the second was let go with the first, as it began. The
  album differs for it in four places: at 6:18 and 6:46, where of two
  cellos on a low C one is held two or three seconds longer, at 11:40, a
  harp note, and at 17:32, where the viola says a D twice. Measured, not
  heard.
- The drone steps out of `close`, in the finale, where its E stood a
  semitone under the F of the chord and of the widow's voice, and comes
  back on the E of `alone`, the last section. Chosen by ear among four
  versions of the ending. It changes the last half minute and nothing
  before.

### The loops

A loop takes its note once and holds it for seconds, while the chords
change under it. It now reads the chords it will be held over, and takes
a note that none of them stands a semitone from. The author heard it on
*Solstice* and kept it for every piece, then heard every changed place
of *Solstice*, of the third part of *Nebula* and of *Mirage*, as it was
and then as it is. *Mirage* has nine such notes, and differs from 0:57
to 8:16.

*Shore* changes by the same rule, from 2:33 to 8:48, and that was not
heard. The engine's notes say that the rule leaves *Shore* as it was:
this was read over its first two minutes, which are the third version to
the sample here too. It was found for this version: the engine as it was
before the rule renders the *Shore* of the third version, and with the
rule it renders this one. Over the stretch that changed, the level is
within a tenth of a decibel of what it was, and the highest peak of the
piece is lower, at 0.39 of full scale against 0.46.

## How it was made

The engine at commit `2bdc3309fbfdb27b1ca808dd266362b0d430f7cf` of
<https://github.com/TracelineStudio/traceline-score>, built with the
`soundfont` feature. The commands are run from the root of that clone,
with this repository cloned beside it.

All eleven files were rendered for this version, and five came out as
they were.

The albums, each a playlist that ends by itself. *Nebula*:

```bash
cargo run -p traceline-ambient --release --example render -- --playlist crates/ambient/playlists/nebula.txt --bits 16 --out Nebula.wav
```

*Solstice*, which is played on recorded instruments and is given the
general bank built by `crates/ambient/bank/fetch.sh`, from the recipe of
that commit:

```bash
cargo run -p traceline-ambient --release --features soundfont --example render -- --playlist crates/ambient/playlists/solstice.txt --soundfont target/ambient/traceline-ambient.sf2 --bits 16 --out Solstice.wav
```

and each again with `--binaural` for the headphone version.

The written pieces, *Attic*, *Lantern*, *Mirage*, *Shore* and *Tide*, each
played through twice and left at its own end, by the playlist of its name
in `sources/`:

```bash
cargo run -p traceline-ambient --release --example render -- --playlist ../traceline-score-music/sources/lantern.txt --bits 16 --out Lantern.wav
```

The generated pieces have no end. *Cloister* and *Chapel* are eight minutes
of each, and *Chapel* is given the same bank:

```bash
cargo run -p traceline-ambient --release --example render -- --piece crates/ambient/pieces/cloister.txt --minutes 8 --bits 16 --out Cloister.wav
```

```bash
cargo run -p traceline-ambient --release --features soundfont --example render -- --piece crates/ambient/pieces/chapel.txt --soundfont target/ambient/traceline-ambient.sf2 --minutes 8 --bits 16 --out Chapel.wav
```

Their last eighteen seconds are faded out afterwards, which the engine does
not do for a piece left by the clock:

```bash
ffmpeg -i Cloister.wav -af "afade=t=out:st=462:d=18" -c:a pcm_s16le Cloister-faded.wav
```

Each file is then encoded with `flac --best --verify`. Up to the fade, a
render made this way is the published one to the sample; the checksums in
`SHA256SUMS` are those of the FLAC files, tags included.

The tags hold accented letters. `flac` reads a tag in the language
settings of the terminal, and where those know no accent it writes each
accented letter as « ## »: give it `--no-utf8-convert`, or check the tags
with `metaflac --no-utf8-convert --export-tags-to=-`.
