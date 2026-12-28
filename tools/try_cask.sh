#!/bin/bash
# try_cask.sh: installs the cask of this tap, looks at what is there, and removes it again.
# For machines that are thrown away afterwards.
set -euo pipefail
cask=trippy3/tap/neuedit app="/Applications/Neu Edit.app"
link=$(brew --prefix)/bin/neuedit
wrong=0
same() { # NAME FOUND EXPECTED
  if [ "$2" = "$3" ]; then echo "ok     $1: $2"; else echo "WRONG  $1: \"$2\", not \"$3\""; wrong=1; fi
}
gone() { if [ -e "$1" ] || [ -L "$1" ]; then echo "WRONG  still there: $1"; wrong=1; else echo "ok     gone: $1"; fi; }

version=$(sed -n 's/^  version "\(.*\)"$/\1/p' "$(brew --repository trippy3/tap)/Casks/neuedit.rb")
[ -n "$version" ] || { echo "the cask has no version" >&2; exit 1; }
gone "$app"
gone "$link"
[ "$wrong" = 0 ] || exit 1

brew install "$cask"
same "version by the command" "$(neuedit --version)" "neuedit $version"
same "version of the app" "$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$app/Contents/Info.plist")" "$version"
same "version in Homebrew" "$(brew list --cask --versions neuedit)" "neuedit $version"
same "command that is found" "$(command -v neuedit)" "$link"
same "where the link leads" "$(readlink "$link")" "$app/Contents/MacOS/neuedit"

brew uninstall --cask neuedit
gone "$app"
gone "$link"
gone "$(brew --caskroom)/neuedit"
exit "$wrong"
