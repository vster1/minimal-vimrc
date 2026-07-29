#!/usr/bin/env bash
# Link the vimrc and install the git hooks described in config/hooks.yml.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0
BACKUP="$HOME/.vimrc.bak"

usage() {
  printf 'usage: %s [--dry-run]\n' "$(basename "$0")"
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'unknown option: %s\n' "$arg" >&2; usage >&2; exit 2 ;;
  esac
done

run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf 'would run: %s\n' "$*"
  else
    "$@"
  fi
}

prepare_dirs() {
  run mkdir -p "$HOME/.vim/backup" "$HOME/.vim/undo"
}

link_vimrc() {
  local target="$HOME/.vimrc"
  if [ -e "$target" ] || [ -L "$target" ]; then
    if [ ! -e "$BACKUP" ] && [ ! -L "$target" ]; then
      run mv "$target" "$BACKUP"
    fi
  fi
  run ln -sfn "$ROOT/.vimrc" "$target"
}

install_hooks() {
  local git_dir name hook
  if ! git_dir="$(git -C "$ROOT" rev-parse --git-dir 2>/dev/null)"; then
    printf 'not a git checkout, skipping hooks\n'
    return 0
  fi
  case "$git_dir" in
    /*) : ;;
    *) git_dir="$ROOT/$git_dir" ;;
  esac
  for hook in "$ROOT"/hooks/*; do
    [ -f "$hook" ] || continue
    name="$(basename "$hook")"
    if [ -e "$git_dir/hooks/$name" ] && [ ! -L "$git_dir/hooks/$name" ]; then
      printf 'keeping existing hook: %s\n' "$name"
      continue
    fi
    run ln -sfn "$hook" "$git_dir/hooks/$name"
  done
}

main() {
  prepare_dirs
  link_vimrc
  install_hooks
  printf 'done\n'
}

main "$@"
