#!/usr/bin/env bash
## Align the code of a deployed CRM to origin/main without losing its own data.
##
## The .gitignore published on origin/main decides who owns a file:
##   - ignored files belong to the CRM: they are kept as they are, even when an
##     older release (or a local commit) was tracking them;
##   - any other file belongs to the repository: it is replaced by origin/main.
##
## Local code changes which are not just line endings or old releases stop the
## deploy before touching anything, unless it is launched with force=1.
##
## Usage: sync_code <backup-dir> [force]

sync_code() {
  local backup=$1 force=$2 target=origin/main base rules file added removed history_hash commit known
  local locals=()

  if [ -e "$(git rev-parse --git-path MERGE_HEAD)" ]; then
    echo "Unfinished merge found, run 'git merge --abort' on the server first."
    return 1
  fi

  ## Permissions are managed by 'make fix-permissions'
  git config core.fileMode false
  git fetch -q origin main
  base=$(git merge-base HEAD "$target")

  mkdir -p "$backup"
  chmod 700 "$backup"
  rules="$backup/gitignore"
  git show "$target:.gitignore" > "$rules"
  git ls-files -z --cached --ignored --exclude-from="$rules" > "$backup/runtime.lst"

  while IFS=$'\t' read -r -d '' added removed file; do
    if [ "$added" = 0 ] && [ "$removed" = 0 ]; then continue; fi
    if grep -qzxF -- "$file" "$backup/runtime.lst"; then continue; fi
    if [ ! -f "$file" ]; then continue; fi
    known=
    history_hash=$(tr -d '\r' < "$file" | git hash-object --stdin)
    for commit in $(git log --format=%h "$target" -- "$file"); do
      if [ "$(git show "$commit:$file" 2>/dev/null | tr -d '\r' | git hash-object --stdin)" = "$history_hash" ]; then
        known=1
        break
      fi
    done
    if [ -z "$known" ]; then locals+=("$file"); fi
  done < <(git diff --no-renames --ignore-space-at-eol --numstat -z "$base")

  if [ ${#locals[@]} -gt 0 ]; then
    echo "Local code changes not available on $target:"
    printf '  - %s\n' "${locals[@]}"
    if [ "$force" != 1 ]; then
      echo "Nothing was changed. Move them to the repository (or docker-compose.override.yml),"
      echo "then run the deploy again with force=1 to discard them (a backup is kept)."
      return 1
    fi
  fi

  ## Everything needed to go back: local commits, uncommitted changes, CRM files
  git branch -f "backup/$(basename "$backup")" HEAD
  git diff --binary HEAD > "$backup/uncommitted.patch"
  while IFS= read -r -d '' file; do
    if [ -e "$file" ]; then printf '%s\0' "$file"; fi
  done < "$backup/runtime.lst" > "$backup/runtime-existing.lst"
  tar -cpf "$backup/runtime.tar" --null -T "$backup/runtime-existing.lst"

  git reset -q --hard "$target"
  tar -xpf "$backup/runtime.tar"
  echo "Code aligned to $(git rev-parse --short HEAD), backup: $backup"
}
