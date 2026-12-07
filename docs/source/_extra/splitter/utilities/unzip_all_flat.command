#!/bin/bash
# Unzip All Flat.command — place this at the top of your Scans folder
# and double-click it any time you've added new zips anywhere inside.
# It recursively finds every *_split.zip under this folder and unzips
# each one directly into its own containing folder (no wrapper folder,
# no section-folder collisions) -- wherever it happens to live in the
# tree (11am/split/v0/, 4pm/split/v1/, etc.).
#
# A Terminal window will briefly appear to show progress; press any
# key to close it when done.

cd "$(dirname "$0")"

echo "Recursively flattening zips under: $(pwd)"
echo ""

count=0
while IFS= read -r -d '' zipfile; do
  dest=$(dirname "$zipfile")
  echo "  $zipfile -> $dest/"
  unzip -j -o -q "$zipfile" -d "$dest"
  count=$((count + 1))
done < <(find . -iname "*_split.zip" -print0)

echo ""
echo "Done -- unzipped $count archive(s)."
echo "Press any key to close this window..."
read -n 1 -s
