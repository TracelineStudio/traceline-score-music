# Traceline Ambient: the music

Music made with [Traceline Ambient](https://github.com/TracelineStudio/traceline-score),
a tool for making ambient and lofi music in plain text: an album, *Nebula*,
a mini album, *Solstice*, and the pieces that ship with the engine.

The audio is not in this repository. Each version is published as a
[release](https://github.com/TracelineStudio/traceline-score-music/releases),
with its files attached, in FLAC. What is kept here is what says how each
version was made, so that it can be made again.

## Listening

In the browser, with nothing to download:
**<https://tracelinestudio.github.io/traceline-score-music/>**. The page
is `docs/index.html` here, and `publish.sh` builds and publishes it with
its own copy of the audio: the top of that script says why.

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
  commit of the engine and the commands that rendered it;
- `SHA256SUMS`: the checksums of the published files.

`release.sh` makes a version: it renders every piece again with the engine
as it is, says which files changed, sets the page and writes the folder of
the version, then publishes it once its notes are written. The top of that
script says how.

`sources/` holds the small playlists that say how often a written piece is
played through before it is left at its own end. They read the pieces from
a clone of the engine at `../traceline-score`.

## Licence

The music is under the Creative Commons Attribution 4.0 International
licence: see [`LICENSE`](LICENSE). You may share it and build on it, for
any purpose, as long as you give credit:

> Music by Mickaël Rémond, made with Traceline Ambient, CC BY 4.0.

Some pieces are rendered with instrument samples made by others, who are
owed their own credit. They are named in [`CREDITS.md`](CREDITS.md).
