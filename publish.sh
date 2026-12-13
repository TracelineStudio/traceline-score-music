#!/bin/sh
# Builds the page that plays the music, with the audio it plays, and
# publishes it.
#
#   ./publish.sh          builds it in site/, to be tried there
#   ./publish.sh --push   builds it and publishes it
#
# It reads the files of the release from audio/, where they are made (see
# releases/DATE/release.md), the page from docs/index.html, and the
# pinned text downloads from score-packs/. It needs unzip and shasum.
#
# Why the page has its own copy of the audio: the browsers built on WebKit,
# Safari among them, refuse a sound that reaches them through a redirect to
# another site, which is how a release serves its files. Served beside the
# page, there is none.
#
# Why an album is cut: a file served this way may not pass 100 MB, and an
# album is twice that. It is cut every two minutes, without loss and to the
# sample, and the page joins the pieces again as it plays. docs/index.html
# says how long a piece is and, on one line for each album, how many
# samples it has and whether it has a render for headphones: this script
# refuses to build if an album is not on the page or no longer matches.
#
# To add an album: its name in « albums » below, as its file is named in
# audio/, and what the page asks for, which the top of its script says.
#
# The published site is one commit on the gh-pages branch, replaced each
# time, so that the repository does not keep every version of the audio.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
audio=${AUDIO:-$here/audio}
site=$here/site
page=$here/docs/index.html
albums="Nebula Solstice"
pieces="Attic Blazing-Rides Chapel Cloister Lantern Mirage Shore Tide"

frames=$(sed -n 's/.*const SEGMENT_FRAMES = \([0-9]*\);.*/\1/p' "$page")
# The line the page has for an album, by its id.
line() { grep "{ id: \"$1\", " "$page" || true; }

rm -rf "$site"
mkdir -p "$site/audio"
cp "$page" "$site/index.html"
cp "$here/docs/favicon.png" "$here/docs/apple-touch-icon.png" "$site/"
# Nothing here is to be processed: the files are served as they are.
touch "$site/.nojekyll"

# Keep earlier pack URLs working when the page begins linking to a new one.
for pack in "$here"/score-packs/v*/score-pack.zip; do
    directory=$(dirname "$pack")
    to=$site/scores/$(basename "$directory")
    (cd "$directory" && shasum -a 256 -c SHA256SUMS)
    mkdir -p "$to"
    unzip -q "$pack" -d "$to"
    cp "$pack" "$directory/SHA256SUMS" "$to/"
done

for piece in $pieces; do
    cp "$audio/$piece.flac" "$site/audio/$piece.flac"
done

# Cuts one render of an album into pieces of $frames samples: the file, the
# folder it is served from, and the samples the page says it has.
cut() {
    from=$audio/$1.flac
    to=$site/audio/$2
    whole=$3
    total=$(metaflac --show-total-samples "$from")
    if [ "$total" != "$whole" ]; then
        echo "$1.flac has $total samples and the page says $whole: set « frames » on its line in docs/index.html" >&2
        exit 1
    fi
    mkdir -p "$to"
    at=0
    index=0
    while [ "$at" -lt "$total" ]; do
        end=$((at + frames))
        [ "$end" -gt "$total" ] && end=$total
        flac --silent --best -f --skip="$at" --until="$end" \
            -o "$to/$(printf '%03d' "$index").flac" "$from"
        at=$end
        index=$((index + 1))
    done
    echo "$1: $index pieces"
}
for album in $albums; do
    id=$(printf '%s' "$album" | tr '[:upper:]' '[:lower:]')
    said=$(line "$id")
    if [ -z "$said" ]; then
        echo "$album is not on the page: add a line for « $id » to ALBUMS in docs/index.html" >&2
        exit 1
    fi
    whole=$(printf '%s' "$said" | sed -n 's/.*frames: \([0-9]*\).*/\1/p')
    cut "$album" "$id" "$whole"
    case $said in
        *"binaural: true"*) cut "$album-binaural" "$id-binaural" "$whole" ;;
    esac
done

du -sh "$site" | sed 's/\t.*/ in site\//'

[ "${1:-}" = "--push" ] || exit 0

# One commit holding the site and nothing else, with no parent.
cd "$here"
index=$(mktemp)
rm -f "$index"
GIT_INDEX_FILE=$index GIT_WORK_TREE=$site git add -A .
tree=$(GIT_INDEX_FILE=$index git write-tree)
rm -f "$index"
commit=$(git commit-tree "$tree" -m "The page and the audio it plays, from $(git rev-parse --short HEAD)")
git push --force origin "$commit:refs/heads/gh-pages"
echo "published"
