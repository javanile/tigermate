#!/usr/bin/env bash
set -e

## Copy the prototypes of the files owned by the running CRM (ignored by git).
## Existing files are never overwritten. Newer coreutils make `cp -n` exit with
## an error when a file is skipped, so every file is checked explicitly.
cd lib/prepare
find . -type f | while read -r file; do
  if [ ! -e "../$file" ]; then
    mkdir -p "../$(dirname "$file")"
    cp -p "$file" "../$file"
  fi
done
