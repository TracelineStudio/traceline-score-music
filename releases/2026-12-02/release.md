# 2026-12-02

The fifth version: one piece more, *Blazing Rides*. The eleven other
files are those of the fourth version, to the bit: they were not rendered
again.

| File | Length | What |
| --- | --- | --- |
| `Nebula.flac` | 32:37 | the album, for loudspeakers |
| `Nebula-binaural.flac` | 32:37 | the album, for headphones |
| `Solstice.flac` | 18:09 | a mini album, for loudspeakers |
| `Solstice-binaural.flac` | 18:09 | the same, for headphones |
| `Attic.flac` | 3:55 | a lofi piece with a written form |
| `Blazing-Rides.flac` | 6:23 | a piece in four parts, for brass, strings and timpani |
| `Chapel.flac` | 8:00 | loops for recorded instruments |
| `Cloister.flac` | 8:00 | loops |
| `Lantern.flac` | 2:18 | built on a synthesiser arpeggio |
| `Mirage.flac` | 8:23 | in a scale the six modes do not hold |
| `Shore.flac` | 8:54 | ambient loops meeting a small rhythm |
| `Tide.flac` | 3:09 | for the arpeggiator, written not to repeat |

All are 48 kHz, 16 bits, stereo, seed 1, with no finishing: the level is
the engine's own.

## What changed since the fourth version

### Blazing Rides

New. Four parts played as one piece of music, each left at its own end
as the next comes in:

- the oath, a march in D minor, come from far off and gone by;
- the riders, a gallop in A minor, on the trumpet;
- the return, a slow chorale in G minor, with no figure and no drum;
- the ascent, back in D minor, which ends on the four themes two by two
  and on a chord.

The second of those two pairs and the last chord sound a tone higher
than the rest, in E minor. Nothing prepares that lift.

It is played on recorded horns, trumpet, trombones, tuba, timpani, short
strings and tubular bells, with a choir and a low brass that are the
engine's own. It is called a piece and not an album because of its
length, and has one render, for loudspeakers.

What an ear settled, and what it did not:

- The author heard its four themes and kept them all; heard the four at
  once, which was too loaded; and kept, of three lighter ways for them
  to meet, two at a time.
- The author heard the piece through on 2026-12-01, when it ended in D
  minor, and said it holds for this version, which may be reworked
  later. It was heard on headphones, placed around the listener, and not
  as the render published here places it.
- The author heard the lift that day, from the four bars that lead to
  the two pairs, and said it holds. It was not heard in the piece played
  through.
- Its levels are set by measure.

### The eleven other files

They are the files of the fourth version: their checksums are the same.
The engine has changed since it rendered them, and they were not
rendered again for this version. On the page, each is still linked to
its text as the engine had it then.

## How it was made

*Blazing Rides*: the engine at commit
`2ab39de4acdbea0705c7c015bda9fd67855e1daa` of
<https://github.com/TracelineStudio/traceline-score>, built with the
`soundfont` feature, and the general bank built by
`crates/ambient/bank/fetch.sh` from the recipe of that commit. The
command is run from the root of that clone:

```bash
cargo run -p traceline-ambient --release --features soundfont --example render -- --playlist crates/ambient/playlists/blazing-rides.txt --soundfont target/ambient/traceline-ambient.sf2 --bits 16 --out Blazing-Rides.wav
```

The playlist is the engine's own, as for the albums: it plays each part
through once and ends by itself, so nothing is added to `sources/`.

The file is then encoded with `flac --best --verify`; the checksums in
`SHA256SUMS` are those of the FLAC files, tags included.

The eleven other files were rendered by the engine at commit
`2bdc3309fbfdb27b1ca808dd266362b0d430f7cf`, as
[`releases/2026-11-30/release.md`](../2026-11-30/release.md) says.
