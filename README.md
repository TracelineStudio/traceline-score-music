# Traceline Ambient: the music

Music made with [Traceline Ambient](https://github.com/TracelineStudio/traceline-score),
a tool for making ambient and lofi music in plain text: an album, *Nebula*,
a mini album, *Solstice*, and a catalog of individual pieces.

This repository is the home of the text scores. The audio is published
separately as FLAC on the
[releases page](https://github.com/TracelineStudio/traceline-score-music/releases).

## Listening

In the browser, with nothing to download:
**<https://tracelinestudio.github.io/traceline-score-music/>**. The page
is `docs/index.html` here, and `publish.sh` builds and publishes it with
its own copy of the audio: the top of that script says why. Choose **Read
it as text** on an album or **Text** on a piece to read the score without
leaving the page. A playlist opens with its own text and lets you choose
each of its score files in playing order.

To keep the files, take the latest
[release](https://github.com/TracelineStudio/traceline-score-music/releases/latest).

| File | Is |
| --- | --- |
| `Nebula.flac` | the album as one piece of music, about thirty-two minutes, for loudspeakers |
| `Nebula-binaural.flac` | the same, placed around the head: for headphones only |
| `Solstice.flac` | a mini album as one piece of music, about eighteen minutes, for loudspeakers |
| `Solstice-binaural.flac` | the same, placed around the head: for headphones only |
| `Attic.flac`, `Blazing-Rides.flac`, `Chapel.flac`, `Cloister.flac`, `Lantern.flac`, `Mirage.flac`, `Shore.flac`, `Tide.flac` | the other pieces, each on its own |

## The renders change

The music is not recorded: it is rendered by the engine from a piece written
as text. The same piece, the same seed and the same version of the engine
always give the same file, to the bit. A later version of the engine may
sound different, and is meant to when it sounds better.

A version here is therefore a date. Each has a folder under `releases/`
holding:

- `release.md`: what is in it, how long each piece is, and the exact
  revisions and commands that rendered it. New builds record the catalog
  commit, score-pack checksum, engine commit and bank recipe checksum;
- `SHA256SUMS`: the checksums of the published files.

`release.sh` makes a version from this repository's committed catalog.
It uses the sibling `../traceline-score` checkout (or `ENGINE`) only for
its renderer and bank recipe. It compares the new audio with the previous
version, updates the page and writes a draft release folder. The top of
that script explains how to build and publish in separate steps.

## Scores and offline pack

- `pieces/` holds the scores and their companion files.
- `playlists/` holds the album and listening playlists, including the
  repeat instructions used for standalone FLACs.
- `sketches/` holds composition experiments and accompanying notes.
  Technical notation, reading-transport and recording-input demos remain
  with the engine. A sketch that calls for a bank or recording still
  needs that input; the pack contains no audio or instrument samples.

Download [score pack v1](score-packs/v1/score-pack.zip) and its
[SHA256SUMS](score-packs/v1/SHA256SUMS) into the same directory. To verify
and extract it:

```sh
shasum -a 256 -c SHA256SUMS
unzip score-pack.zip -d score-pack
```

Keep the relative paths and include `LICENSE` and `CREDITS.md` when
redistributing the pack. For automated consumers, pin both the archive
URL at a full Git commit and the expected SHA-256; do not download from
`main` at build time. Bundle the files at build time for offline use.
The original score and playlist sources were imported from Traceline
Score at `34906b9eeb280fd2d1f345ad33d9454b4dbc7080`, with paths adjusted
for the catalog layout. The pack version also includes the local
standalone playlists.

When the catalog changes, create a new pack with
`python3 score-pack.py build v2` (or the next version) and set
`score-packs/current` to that version. Keep older packs intact so pinned
URLs stay valid. `python3 score-pack.py check v2` verifies that the new
pack matches the catalog. A local `./release.sh` build repoints the page's
text links to the pack used for the render.

To check the text viewer, serve the built `site/` over HTTP. With
Playwright and its Chromium browser installed, run
`node tests/score-viewer.cjs http://127.0.0.1:8000/` (use the URL of the
local site). Set `SCORE_BROWSER=webkit` to use Playwright's WebKit instead.
The check opens the catalog text links and compares what the viewer shows
with the files in the served pack.

## Licence

The catalog scores, playlists, composition sketches, companion files
and published music renders are under the Creative Commons Attribution
4.0 International licence: see [`LICENSE`](LICENSE). Earlier Apache 2.0
permissions are unchanged. You may share the music and build on it for
any purpose, as long as you give credit and indicate any changes:

> Music by Mickaël Rémond, made with Traceline Ambient, CC BY 4.0.

Some pieces are rendered with instrument samples made by others, who are
owed their own credit. They are named in [`CREDITS.md`](CREDITS.md).
