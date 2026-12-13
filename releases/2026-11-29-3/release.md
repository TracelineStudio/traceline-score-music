# 2026-11-29-3

The third version, made the same day as the first two: *Solstice* rendered
again, with a wind of its own for each of its three parts, and the
artist's name written right in every file. *Solstice* is no longer a trial
version.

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

## What changed since the second version

*Solstice* does not sound as it did in its first two parts, where their
wind is heard: as each opens, in the widow's storm, and as each is left.
Its three parts shared one wind, which sweeps. Now the widow has a low
wind that comes in surges, and the lion a bright and steady one, held to
four tenths of the level the other had. The finale keeps the sweeping
wind, and is what it was to the sample. Not a note changed, and the album
is as long as it was.

It is no longer a trial version. Its three parts and the playlist that
joins them ship with the engine, as `crates/ambient/pieces/solstice-1.txt`,
`solstice-2.txt` and `solstice-3.txt`, and
`crates/ambient/playlists/solstice.txt`.

The artist's name is right in the tags of every file. Since the first
version it read « Micka##l R##mond ». The tags were rewritten in place and
the sound was not touched: the audio checksum each file carries, which
`metaflac --show-md5sum` shows, is the one it had.

So the nine other files hold the sound of the second version, to the
sample, but are not its files to the bit: their checksums in `SHA256SUMS`
differ from the second version's, because their tags do.

## How it was made

The engine at commit `6b6ef69746471650d831b784d62039a449dfc347` of
<https://github.com/TracelineStudio/traceline-score>, built with the
`soundfont` feature. The commands are run from the root of that clone,
with this repository cloned beside it.

Only *Solstice* was rendered for this version. The nine other files were
rendered for the second, at commit `0f53b8a`. Since then the engine's code
changed in its tests only, and none of their texts changed: the commands
below give their sound again to the sample. That was checked for *Lantern*
and *Tide*.

The albums, each a playlist that ends by itself. *Nebula*:

```bash
cargo run -p traceline-ambient --release --example render -- --playlist crates/ambient/playlists/nebula.txt --bits 16 --out Nebula.wav
```

*Solstice*, which is played on recorded instruments and is given the
general bank built by `crates/ambient/bank/fetch.sh`:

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
