#!/bin/bash
# propose.sh VERSION: opens a pull request with the cask as tools/update_cask.py left it.
# It may be run again after any failure, and goes on from there. A pull request that somebody
# closed is not opened again.
set -euo pipefail
version=$1 branch=neuedit-$1 cask=Casks/neuedit.rb

# A fork may have a branch of that name, too.
known=$(gh pr list --head "$branch" --state all --json number,state,isCrossRepository \
  --jq 'map(select(.isCrossRepository | not))[0] // empty | "#\(.number) \(.state)"')
if [ -n "$known" ]; then
  echo "There is a pull request for $version: $known"
  exit 0
fi

git switch -q -c "$branch"
git add "$cask"
git -c user.name="github-actions[bot]" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
  commit -q -m "neuedit $version"

# 0: it is there, 2: it is not. Anything else is a failure.
there=0
git ls-remote --exit-code --heads origin "refs/heads/$branch" > /dev/null || there=$?
case $there in
  0) # A run before pushed it and then failed. It has to be the same change, and nothing else.
    git fetch -q origin "refs/heads/$branch"
    if [ "$(git diff --name-only "HEAD^...FETCH_HEAD")" != "$cask" ] || ! git diff --quiet HEAD FETCH_HEAD -- "$cask"; then
      echo "The branch $branch has something else in it. Look at it, and delete it." >&2
      exit 1
    fi
    echo "$branch is there without a pull request." ;;
  2) git push -q origin "$branch" ;;
  *) exit 1 ;;
esac

gh pr create --head "$branch" --title "neuedit $version" --body \
"The version and the hash of [Neu Edit $version](https://github.com/Trippy3/neuedit/releases/tag/v$version), and nothing else.

The hash is as in SHA256SUMS, and the attestation names the release workflow. The checks start with \"Approve workflows to run\"."
