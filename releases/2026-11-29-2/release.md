# 2026-11-29-2

The second version, made the same day as the first: a second album,
*Solstice*, in a trial version, and everything rendered again by the
engine as it is now.

| File | Length | What |
| --- | --- | --- |
| `Nebula.flac` | 32:37 | the album, for loudspeakers |
| `Nebula-binaural.flac` | 32:37 | the album, for headphones |
| `Solstice.flac` | 18:09 | a second album, in a trial version, for loudspeakers |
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

## What changed since the first version

*Solstice* is new. It is three parts heard as one piece of music: a
widow's theme on a viola, from the shadow to the sun; a lion's on a horn,
the other way round; and a finale where the two meet, with choirs. It is a
trial version: its three parts and the playlist that joins them are still
sketches in the engine's repository, under `crates/ambient/pieces/sketches/`,
and are expected to change.

Five pieces do not sound as they did, because their text changed:

- *Cloister* and *Shore* are in a pythagorean tuning, and *Shore*'s rhythm
  is looser;
- *Mirage* is in a just tuning, and its hand drum is looser;
- *Tide* has gusts of wind, and *Attic* a whistling one.

`Nebula.flac`, `Nebula-binaural.flac`, `Chapel.flac` and `Lantern.flac` are
the files of the first version, to the bit: their checksums are the same.

## How it was made

The engine at commit `0f53b8a04844f82db392726c217b01f636e36917` of
<https://github.com/TracelineStudio/traceline-score>, built with the
`soundfont` feature. The commands are run from the root of that clone,
with this repository cloned beside it.

The albums, each a playlist that ends by itself. *Nebula*:

```bash
cargo run -p traceline-ambient --release --example render -- --playlist crates/ambient/playlists/nebula.txt --bits 16 --out Nebula.wav
```

*Solstice*, which is played on recorded instruments and is given the
general bank built by `crates/ambient/bank/fetch.sh`:

```bash
cargo run -p traceline-ambient --release --features soundfont --example render -- --playlist crates/ambient/pieces/sketches/solstice-playlist.txt --soundfont target/ambient/traceline-ambient.sf2 --bits 16 --out Solstice.wav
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
render made this way is the published one to the bit; the checksums in
`SHA256SUMS` are those of the FLAC files, tags included.
