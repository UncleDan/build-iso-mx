#!/bin/bash
# Fetches the MX Smoothhound configurations, fonts, icons and cursor (about 70 MB, too
# much for this repository) into Themes/mxsmoothhound/dotfiles.  Run before build-iso.
#
# Usage: Tools/get-smoothhound-dotfiles.sh [commit]

set -e

url=https://github.com/UncleDan/dotfiles
commit=${1:-8ff6157feb146cac27253e8a937d925b5af14447}    # branch mx-smoothhound
dir=$(cd "$(dirname "$0")/.." && pwd)/Themes/mxsmoothhound/dotfiles

rm -rf "$dir"
git init -q "$dir"
git -C "$dir" remote add origin "$url"
git -C "$dir" sparse-checkout set --no-cone /LICENSE '/LabWC-1920x1080/' '/Openbox-1920x1080/' \
    /fonts/iosevka/ '/LabWC-1920x1200/*.tar.gz'
git -C "$dir" fetch -q --depth 1 --filter=blob:none origin "$commit"
git -C "$dir" -c advice.detachedHead=false checkout -q FETCH_HEAD
rm -rf "$dir/.git"
echo "$commit" > "$dir/COMMIT"
du -sh "$dir"
