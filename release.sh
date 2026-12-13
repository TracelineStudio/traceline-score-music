#!/bin/sh
# Renders every piece again with the engine as it is now, and brings the
# page and the release up to it.
#
#   ./release.sh            renders, compares, sets the page, builds site/
#   ./release.sh --publish  publishes what the first made
#
# It is in two steps because of what lies between them: listening to what
# changed, and writing in releases/DATE/release.md what was heard and what
# was only measured. The first step publishes nothing and may be run
# again; the second refuses to go while the notes still hold a line that
# starts with « TO WRITE ».
#
# The engine is the clone beside this one, ../traceline-score, at the
# commit it is on: the playlists in sources/ read their pieces there. It
# must have no change of its own under crates/, and its commit must be on
# GitHub before anything is published, since the page links each piece to
# its text at that commit.
#
# The new files are made in audio/next/ and those of the last version stay
# in audio/ until the new ones are published, so that both can be heard.
# A render that comes out as it was, to the sample, is not a new file: the
# published one is kept, to the bit, and its checksum does not move.
#
# To add a piece: a line in « The renders » below, and what publish.sh and
# docs/index.html ask for, which the top of each says.
#
# It needs cargo, flac, ffmpeg and, to publish, gh.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
audio=$here/audio
next=$audio/next
page=$here/docs/index.html
rate=48000
engine_url=https://github.com/TracelineStudio/traceline-score
music_url=https://github.com/TracelineStudio/traceline-score-music
todo="TO WRITE"

if [ ! -d "$here/../traceline-score/crates/ambient" ]; then
    echo "no engine beside this repository: clone $engine_url as ../traceline-score" >&2
    exit 1
fi
engine=$(cd "$here/../traceline-score" && pwd)

# Whether the engine's commit is on GitHub, as far as this clone knows.
pushed() { [ -n "$(git -C "$engine" branch -r --contains "$1" 2>/dev/null)" ]; }

# A number of samples as the page writes a length.
clock() { printf '%d:%02d' $(($1 / rate / 60)) $(($1 / rate % 60)); }

# ---------------------------------------------------------------- publish

if [ "${1:-}" = "--publish" ]; then
    if [ ! -f "$next/version" ]; then
        echo "nothing to publish: run ./release.sh first" >&2
        exit 1
    fi
    version=$(cat "$next/version")
    commit=$(cat "$next/commit")
    short=$(printf '%s' "$commit" | cut -c1-7)
    notes=$here/releases/$version/release.md

    if grep -n "^$todo" "$notes" >&2; then
        echo "releases/$version/release.md still has these lines to write" >&2
        exit 1
    fi
    git -C "$engine" fetch --quiet origin || true
    if ! pushed "$commit"; then
        echo "the engine's commit $short is not on GitHub: push it, the page links to it" >&2
        exit 1
    fi
    cd "$here"
    if [ "$(git branch --show-current)" != main ]; then
        echo "this repository is not on main" >&2
        exit 1
    fi

    # Each step is skipped when it is already done, so that a publication
    # stopped half way is taken up again by the same command.
    git add docs/index.html "releases/$version/release.md" "releases/$version/SHA256SUMS"
    git diff --cached --quiet ||
        git commit --quiet -m "Render everything again with the engine at $short"
    git rev-parse -q --verify "refs/tags/$version" >/dev/null || git tag "$version"
    git push --quiet origin main "refs/tags/$version"

    if ! gh release view "$version" >/dev/null 2>&1; then
        # What the release says: the first paragraph of the notes, and
        # where the rest is.
        body=$next/release-body.md
        {
            awk 'NR > 1 && /^\| / { exit } NR > 1 { print }' "$notes"
            echo "48 kHz, 16 bits, FLAC. What changed, what was heard of it and what was only measured, and how each file was made, are in [\`releases/$version/release.md\`]($music_url/blob/main/releases/$version/release.md), with the checksums beside it."
            echo
            echo "Music by Mickaël Rémond, CC BY 4.0. Some pieces are rendered with instrument samples made by others: see [\`CREDITS.md\`]($music_url/blob/main/CREDITS.md)."
            echo
            echo "Listen in the browser: <https://tracelinestudio.github.io/traceline-score-music/>"
        } >"$body"
        gh release create "$version" --verify-tag --title "$version" \
            --notes-file "$body" "$next"/*.flac
    fi

    AUDIO=$next "$here/publish.sh" --push

    # The new files are now the published ones.
    mv "$next"/*.flac "$audio/"
    rm -rf "$next"
    echo "version $version is out: the page takes a minute or two to follow"
    exit 0
fi

# ----------------------------------------------------------------- render

commit=$(git -C "$engine" rev-parse HEAD)
short=$(printf '%s' "$commit" | cut -c1-7)
if ! git -C "$engine" diff --quiet HEAD -- crates Cargo.toml Cargo.lock; then
    echo "the engine in $engine has changes that are in no commit: a render of it could not be made again" >&2
    exit 1
fi
git -C "$engine" fetch --quiet origin || true
behind=$(git -C "$engine" rev-list --count HEAD..origin/main 2>/dev/null || echo 0)
warnings=
[ "$behind" = 0 ] ||
    warnings="the engine is at $short, $behind commits behind its main on GitHub: this is not its latest"
pushed "$commit" ||
    warnings="$warnings${warnings:+
}the engine's commit $short is not on GitHub: push it before publishing"
[ -z "$warnings" ] || echo "$warnings"

# The version is named by its day, with -2, -3 for more in a day. One made
# by an earlier run and never published gives its folder, and the notes
# written in it, to this one.
cd "$here"
day=$(date +%Y-%m-%d)
version=$day
n=2
while git rev-parse -q --verify "refs/tags/$version" >/dev/null; do
    version=$day-$n
    n=$((n + 1))
done
old=$(cat "$next/version" 2>/dev/null || true)
if [ -n "$old" ] && [ "$old" != "$version" ] && [ -d "releases/$old" ] &&
    ! git rev-parse -q --verify "refs/tags/$old" >/dev/null; then
    mv "releases/$old" "releases/$version"
fi
before=$(git tag --sort=-creatordate | head -1)

rm -rf "$next"
mkdir -p "$next" "releases/$version"

# The bank of sampled instruments, from the recipe of this commit, and the
# tool that renders. Both are kept here: another session building in the
# engine's clone may replace them under a render.
bank=$next/traceline-ambient.sf2
tool=$next/render
(
    cd "$engine"
    crates/ambient/bank/fetch.sh crates/ambient/bank/recipe.txt target/ambient/bank-sources "$bank"
    cargo build --release -p traceline-score --features soundfont --example render
    cp target/release/examples/render "$tool"
)

# Renders one file, in the background: its name, its title, its album,
# whether it is faded, and what the render tool is asked. A piece left by
# the clock is not ended by the engine: its last eighteen seconds are
# faded here, and what it was before is kept beside it as -raw.
names=
jobs=
one() (
    name=$1 title=$2 album=$3 fade=$4
    shift 4
    wav=$next/$name.wav
    cd "$engine"
    "$tool" "$@" --bits 16 --out "$wav"
    if [ "$fade" = faded ]; then
        mv "$wav" "$next/$name-raw.wav"
        ffmpeg -v error -y -i "$next/$name-raw.wav" \
            -af "afade=t=out:st=462:d=18" -c:a pcm_s16le "$wav"
    fi
    # Without --no-utf8-convert, a terminal whose language settings know
    # no accent has each accented letter of a tag written as « ## ».
    flac --silent --best --verify --no-utf8-convert -f \
        -T "TITLE=$title" -T "ARTIST=Mickaël Rémond" -T "ALBUM=$album" \
        -T "DATE=$(date +%Y)" \
        -T "LICENSE=CC BY 4.0 https://creativecommons.org/licenses/by/4.0/" \
        -T "COMMENT=Made with Traceline Ambient $engine_url" \
        -o "$next/$name.flac" "$wav"
)
render() {
    one "$@" >"$next/$1.log" 2>&1 &
    jobs="$jobs $!:$1"
    names="$names $1"
}

# The renders. An album and Blazing Rides are playlists of the engine,
# which end by themselves. A written piece is played through twice and
# left at its own end, by the playlist of its name in sources/. Cloister
# and Chapel are generated and have no end: eight minutes of each.
lists=crates/ambient/playlists
texts=crates/ambient/pieces
pieces="Traceline Ambient: pieces"
render Nebula "Nebula" "Nebula" whole --playlist $lists/nebula.txt
render Nebula-binaural "Nebula (binaural, for headphones)" "Nebula" whole --playlist $lists/nebula.txt --binaural
render Solstice "Solstice" "Solstice" whole --playlist $lists/solstice.txt --soundfont "$bank"
render Solstice-binaural "Solstice (binaural, for headphones)" "Solstice" whole --playlist $lists/solstice.txt --soundfont "$bank" --binaural
render Attic "Attic" "$pieces" whole --playlist "$here/sources/attic.txt"
render Blazing-Rides "Blazing Rides" "$pieces" whole --playlist $lists/blazing-rides.txt --soundfont "$bank"
render Chapel "Chapel" "$pieces" faded --piece $texts/chapel.txt --soundfont "$bank" --minutes 8
render Cloister "Cloister" "$pieces" faded --piece $texts/cloister.txt --minutes 8
render Lantern "Lantern" "$pieces" whole --playlist "$here/sources/lantern.txt"
render Mirage "Mirage" "$pieces" whole --playlist "$here/sources/mirage.txt"
render Shore "Shore" "$pieces" whole --playlist "$here/sources/shore.txt"
render Tide "Tide" "$pieces" whole --playlist "$here/sources/tide.txt"

failed=
for job in $jobs; do
    name=${job#*:}
    if wait "${job%%:*}"; then
        echo "rendered $name"
    else
        echo "$name failed:" >&2
        cat "$next/$name.log" >&2
        failed=yes
    fi
done
[ -z "$failed" ] || exit 1

# Nothing rendered may have moved under the renders.
if [ "$(git -C "$engine" rev-parse HEAD)" != "$commit" ] ||
    ! git -C "$engine" diff --quiet HEAD -- crates Cargo.toml Cargo.lock; then
    echo "the engine in $engine changed while it was rendered: run this again" >&2
    exit 1
fi

# What changed: the sound of a file is compared with the published one's,
# whatever its tags and whatever encoded it.
changed=
same=
for name in $names; do
    was=$audio/$name.flac
    if [ -f "$was" ] &&
        [ "$(metaflac --show-md5sum "$was")" = "$(metaflac --show-md5sum "$next/$name.flac")" ]; then
        cp "$was" "$next/$name.flac"
        same="$same $name"
    else
        changed="$changed $name"
    fi
done

# The page: the engine's commit in every link to it, the day and the
# commit at its foot, and each length.
edit() {
    sed "$@" "$page" >"$page.new"
    mv "$page.new" "$page"
}
edit -E "s#(traceline-score/(blob|tree)/)[0-9a-f]{40}#\\1$commit#g"
engine_version=$(sed -n 's/^version = "\(.*\)"/\1/p' "$engine/Cargo.toml" | head -1)
awk -v day="$(LC_ALL=C date '+%-d %B %Y')" -v url="$engine_url" \
    -v version="$engine_version" -v commit="$commit" -v short="$short" '
    /<p>Rendered on / {
        print "    <p>Rendered on " day " by"
        print "    <a href=\"" url "\">Traceline Ambient</a> " version ", at commit"
        print "    <a href=\"" url "/tree/" commit "\"><code>" short "</code></a>."
        skip = 1
        next
    }
    /Every piece here is a text file/ { skip = 0 }
    !skip { print }
' "$page" >"$page.new"
mv "$page.new" "$page"
grep -q "tree/$commit\"><code>$short</code>" "$page" || {
    echo "the foot of docs/index.html no longer has the line « Rendered on »: it was not set" >&2
    exit 1
}

for name in $names; do
    total=$(metaflac --show-total-samples "$next/$name.flac")
    length=$(clock "$total")
    title=$(metaflac --no-utf8-convert --show-tag=TITLE "$next/$name.flac" | sed 's/^TITLE=//')
    id=$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]')
    case $name in
        *-binaural)
            # The page gives an album one length for its two renders.
            if [ "$total" != "$(metaflac --show-total-samples "$next/${name%-binaural}.flac")" ]; then
                echo "$name is not as long as ${name%-binaural}" >&2
                exit 1
            fi
            ;;
        *)
            if grep -q "{ id: \"$id\", " "$page"; then
                edit "s/\\({ id: \"$id\", .*frames: \\)[0-9]*/\\1$total/"
            else
                edit -e "s/\\({ file: \"$name.flac\", .*seconds: \\)[0-9]*/\\1$((total / rate))/" \
                    -e "s/\\(aria-label=\"Play $title, \\)[0-9:]*/\\1$length/" \
                    -e "s|\\(<b>$title</b><time>\\)[0-9:]*|\\1$length|"
            fi
            ;;
    esac
done

# The release: the checksums, and the notes with what a tool can say and
# a line for each thing it cannot.
(cd "$next" && shasum -a 256 ./*.flac | sed 's|\./||') >"releases/$version/SHA256SUMS"

notes=releases/$version/release.md
if [ -f "$notes" ] && ! grep -q "$commit" "$notes"; then
    mv "$notes" "$notes.before"
    echo "releases/$version/release.md was for another commit of the engine: kept as release.md.before"
fi
if [ ! -f "$notes" ]; then
    count=$(echo $names | wc -w | tr -d ' ')
    {
        echo "# $version"
        echo
        echo "$todo: a paragraph saying what this version is."
        echo
        echo "| File | Length | What |"
        echo "| --- | --- | --- |"
        for name in $names; do
            what=$(sed -n "s/^| \`$name.flac\` | [0-9:]* | \\(.*\\) |\$/\\1/p" "releases/$before/release.md" 2>/dev/null || true)
            echo "| \`$name.flac\` | $(clock "$(metaflac --show-total-samples "$next/$name.flac")") | ${what:-$todo} |"
        done | sort
        echo
        echo "All are 48 kHz, 16 bits, stereo, seed 1, with no finishing: the level is"
        echo "the engine's own."
        echo
        echo "## What changed since version $before"
        echo
        echo "All $count files were rendered for this version."
        if [ -n "$changed" ]; then
            echo
            echo "These do not sound as the published ones did:"
            echo
            for name in $changed; do echo "- \`$name.flac\`"; done
            echo
            echo "$todo: for each of them, what changed, what was heard of it and what was"
            echo "only measured."
        fi
        if [ -n "$same" ]; then
            echo
            echo "These came out as they were, to the sample. They are the files of"
            echo "version $before, to the bit:"
            echo
            for name in $same; do echo "- \`$name.flac\`"; done
        fi
        echo
        echo "## How it was made"
        echo
        echo "By \`release.sh\` of this repository as it is at this version, which holds"
        echo "the commands, with the engine at commit"
        echo "\`$commit\` of"
        echo "<$engine_url>"
        echo "and the general bank built from the recipe of that commit."
        echo
        echo "The checksums in \`SHA256SUMS\` are those of the FLAC files, tags included."
    } >"$notes"
fi

printf '%s\n' "$version" >"$next/version"
printf '%s\n' "$commit" >"$next/commit"

# The page as it will be, to be tried in site/.
AUDIO=$next "$here/publish.sh"

echo
echo "version $version, engine at $short"
[ -z "$warnings" ] || echo "$warnings"
if [ -z "$changed" ]; then
    echo "every file came out as it was: there is nothing new to publish"
    exit 0
fi
echo "to hear what changed, the new file and then the published one:"
for name in $changed; do
    echo "  afplay $next/$name.flac"
    [ ! -f "$audio/$name.flac" ] || echo "  afplay $audio/$name.flac"
done
echo "then write the lines marked « $todo » in $notes"
echo "and publish with: ./release.sh --publish"
