#!/bin/bash
# only_version.sh BASE: ends with 0 only if HEAD differs from BASE in the version and the hash of
# the cask, and in nothing else.
set -euo pipefail
base=$1 cask=Casks/neuedit.rb
[ "$(git diff --name-status --no-renames "$base" HEAD)" = "$(printf 'M\t%s' "$cask")" ] || exit 1
[ -z "$(git diff --summary "$base" HEAD)" ] || exit 1 # Who may run it.
beside() { # COMMIT: the cask with every version and hash in its place made the same
  git show "$1:$cask" | sed -E 's/^  version "[0-9]+\.[0-9]+\.[0-9]+"$/  version/; s/^  sha256 "[0-9a-f]{64}"$/  sha256/'
}
before=$(beside "$base") after=$(beside HEAD)
[ -n "$before" ] && [ "$before" = "$after" ]
