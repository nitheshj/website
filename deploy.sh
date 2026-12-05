#!/usr/bin/env bash
# Build the site locally and sync the output into the GitHub Pages repo.
# It never commits or pushes: review the diff there, then commit and push yourself.
#
# Usage: ./deploy.sh [path-to-pages-repo]   (default: ~/nitheshj.github.io)
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
DEST="${1:-$HOME/nitheshj.github.io}"

[[ -d "$DEST/.git" ]] || { echo "error: $DEST is not a git repository" >&2; exit 1; }
if [[ -n "$(git -C "$DEST" status --porcelain)" ]]; then
  echo "error: $DEST has uncommitted changes; commit or stash them first" >&2
  exit 1
fi

BUILD="$(mktemp -d)"
trap 'rm -rf "$BUILD"' EXIT

echo "Building with $(hugo version | cut -d' ' -f1-2) ..."
hugo --source "$SRC" --destination "$BUILD" --environment production --minify --cleanDestinationDir --quiet

# Mirror the build into the Pages repo; keep its git data and README.
rsync -a --delete --exclude '/.git' --exclude '/README.md' "$BUILD/" "$DEST/"

echo
echo "Synced into $DEST. Changes:"
git -C "$DEST" status --short | awk '{print $1}' | sort | uniq -c
echo
echo "Next: review, then commit and push:"
echo "  cd $DEST && git diff --stat"
echo "  git add -A && git commit -m \"Rebuild site\" && git push origin master"
