#!/usr/bin/env python3
import argparse
import hashlib
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parent
ARCHIVE = 'score-pack.zip'


def catalog():
    paths = [ROOT / 'LICENSE', ROOT / 'CREDITS.md']
    for directory in ('pieces', 'playlists', 'sketches'):
        paths.extend(path for path in (ROOT / directory).rglob('*') if path.is_file())
    return {path.relative_to(ROOT).as_posix(): path for path in sorted(paths)}


def checksum(archive):
    return f'{hashlib.sha256(archive.read_bytes()).hexdigest()}  {ARCHIVE}\n'


def main():
    parser = argparse.ArgumentParser(description='Build or check a versioned score pack.')
    parser.add_argument('action', choices=('build', 'check'))
    parser.add_argument('version')
    args = parser.parse_args()
    if not (args.version.startswith('v') and args.version[1:].isascii() and args.version[1:].isdigit()):
        parser.error('version must have the form v1, v2, ...')
    directory = ROOT / 'score-packs' / args.version
    archive, sums = directory / ARCHIVE, directory / 'SHA256SUMS'
    files = catalog()
    if args.action == 'build':
        directory.mkdir(parents=True, exist_ok=False)
        with ZipFile(archive, 'x') as pack:
            for name, path in files.items():
                # ZipInfo's fixed timestamp keeps checkout times out of the archive.
                pack.writestr(ZipInfo(name), path.read_bytes(), compress_type=ZIP_DEFLATED)
        sums.write_text(checksum(archive), encoding='ascii')
    else:
        if sums.read_text(encoding='ascii') != checksum(archive):
            parser.exit(1, f'{archive}: SHA-256 mismatch\n')
        with ZipFile(archive) as pack:
            if sorted(pack.namelist()) != list(files):
                parser.exit(1, f'{archive}: paths differ from the catalog\n')
            for name, path in files.items():
                if pack.read(name) != path.read_bytes():
                    parser.exit(1, f'{archive}: {name} differs from the catalog\n')
    print(f'{args.version}: {len(files)} catalog files, SHA-256 {checksum(archive).split()[0]}')


if __name__ == '__main__':
    main()
