#!/usr/bin/env python3
"""Puts the newest published release of Neu Edit into the cask: its version and hash, no more.

Prints the version if the cask changed, and nothing if it is up to date. Any doubt is an error.
"""

import hashlib
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

REPO = "Trippy3/neuedit"
CASK = Path(__file__).resolve().parent.parent / "Casks/neuedit.rb"
VERSION = re.compile(r'^  version "(\d+)\.(\d+)\.(\d+)"$', re.M)
SHA256 = re.compile(r'^  sha256 "[0-9a-f]{64}"$', re.M)


def gh(*args):
    return subprocess.run(["gh", *args], check=True, stdout=subprocess.PIPE, text=True).stdout


def newest():
    """The newest release that is no draft and no candidate, as numbers."""
    tag = json.loads(gh("api", f"repos/{REPO}/releases/latest"))["tag_name"]
    match = re.fullmatch(r"v(\d+)\.(\d+)\.(\d+)", tag)
    if not match:
        sys.exit(f"{tag!r} is no version")
    return tuple(int(part) for part in match.groups())


def checked_hash(version):
    """The hash of the disk image, which is as SHA256SUMS says and was built by the release workflow."""
    name = f"NeuEdit-{version}-macos-arm64.dmg"
    with tempfile.TemporaryDirectory() as folder:
        gh("release", "download", f"v{version}", "-R", REPO, "-D", folder, "-p", name, "-p", "SHA256SUMS")
        image = Path(folder, name)
        sums = dict(reversed(line.split(maxsplit=1)) for line in Path(folder, "SHA256SUMS").read_text().splitlines())
        found = hashlib.sha256(image.read_bytes()).hexdigest()
        if sums.get(name) != found:
            sys.exit(f"SHA256SUMS does not have the hash of {name}")
        gh("attestation", "verify", str(image), "-R", REPO,
           "--signer-workflow", f"{REPO}/.github/workflows/release.yml", "--source-ref", f"refs/tags/v{version}")
    return found


def updated(cask, version, sha256):
    """`cask` with this version and hash. Both must be in it once."""
    cask, versions = VERSION.subn(f'  version "{version}"', cask)
    cask, hashes = SHA256.subn(f'  sha256 "{sha256}"', cask)
    if (versions, hashes) != (1, 1):
        sys.exit("the cask does not have one version and one hash")
    return cask


def main():
    cask = CASK.read_text(encoding="utf-8")
    match = VERSION.search(cask)
    if not match:
        sys.exit("the cask has no version")
    now, new = tuple(int(part) for part in match.groups()), newest()
    if new < now:
        sys.exit(f"the newest release {new} is older than the cask {now}")
    if new > now:
        version = ".".join(map(str, new))
        CASK.write_text(updated(cask, version, checked_hash(version)), encoding="utf-8")
        print(version)


if __name__ == "__main__":
    main()
