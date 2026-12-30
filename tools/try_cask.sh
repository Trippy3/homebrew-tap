#!/bin/bash
# try_cask.sh [BEFORE]: installs the cask of this tap, looks at what is there, and removes it again.
# With the cask as it was BEFORE, a file, and of another version, it first installs that one and
# updates it the way that Neu Edit tells its users to.
# For machines that are thrown away afterwards.
set -euo pipefail
cask=trippy3/tap/neuedit app="/Applications/Neu Edit.app"
link=$(brew --prefix)/bin/neuedit
wrong=0
same() { # NAME FOUND EXPECTED
  if [ "$2" = "$3" ]; then echo "ok     $1: $2"; else echo "WRONG  $1: \"$2\", not \"$3\""; wrong=1; fi
}
gone() { if [ -e "$1" ] || [ -L "$1" ]; then echo "WRONG  still there: $1"; wrong=1; else echo "ok     gone: $1"; fi; }

version_of() { # FILE
  local found
  found=$(sed -n 's/^  version "\(.*\)"$/\1/p' "$1")
  [ -n "$found" ] || { echo "no version in $1" >&2; return 1; }
  echo "$found"
}
installed() { # VERSION
  same "version by the command" "$(neuedit --version)" "neuedit $1"
  same "version of the app" "$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$app/Contents/Info.plist")" "$1"
  same "version in Homebrew" "$(brew list --cask --versions neuedit)" "neuedit $1"
  same "command that is found" "$(command -v neuedit)" "$link"
  same "where the link leads" "$(readlink "$link")" "$app/Contents/MacOS/neuedit"
}
removed() {
  brew uninstall --cask neuedit
  gone "$app"
  gone "$link"
  gone "$(brew --caskroom)/neuedit"
}

file=$(brew --repository trippy3/tap)/Casks/neuedit.rb
version=$(version_of "$file")
before=$version
[ -z "${1:-}" ] || before=$(version_of "$1")
gone "$app"
gone "$link"
[ "$wrong" = 0 ] || exit 1

if [ "$before" != "$version" ]; then
  echo "== $before, updated to $version"
  new=$(mktemp)
  cp "$file" "$new"
  cp "$1" "$file"
  brew install "$cask"
  installed "$before"
  cp "$new" "$file"
  brew upgrade --cask neuedit
  installed "$version"
  removed
fi

echo "== $version, on a Mac without it"
brew install "$cask"
installed "$version"
removed
exit "$wrong"
