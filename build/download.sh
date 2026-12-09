#!/usr/bin/env bash
set -euo pipefail

cd -P -- "$(dirname -- "$0")"

trap 'rm -r sqlite-autoconf-*' EXIT

curl -#fOL "https://sqlite.org/2026/sqlite-autoconf-3550000.tar.gz"

# Verify download.
if hash=$(openssl dgst -sha3-256 sqlite-autoconf-*.tar.gz); then
  if ! [[ $hash =~ 21ba795069fe2197759d1622c281c299e1953c6640c327bc5604e2b0a8367a27 ]]; then
    echo $hash
    exit 1
  fi
fi 2> /dev/null

tar xzf sqlite-autoconf-*.tar.gz

mv sqlite-autoconf-*/sqlite3.c .
mv sqlite-autoconf-*/sqlite3.h .
mv sqlite-autoconf-*/sqlite3ext.h .

GITHUB_TAG="https://github.com/sqlite/sqlite/raw/version-3.55.0"

mkdir -p ext/
cd ext/
curl -#fOL "$GITHUB_TAG/ext/misc/decimal.c"
curl -#fOL "$GITHUB_TAG/ext/misc/ieee754.c"
curl -#fOL "$GITHUB_TAG/ext/misc/regexp.c"
curl -#fOL "$GITHUB_TAG/ext/misc/series.c"
curl -#fOL "$GITHUB_TAG/ext/misc/uint.c"
cd ~-

mkdir -p test/
cd test/
curl -#fOL "$GITHUB_TAG/mptest/mptest.c"
curl -#fOL "$GITHUB_TAG/test/speedtest1.c"
cd ~-

cat *.patch | patch -p0 --no-backup-if-mismatch
