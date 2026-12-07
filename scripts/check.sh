#!/usr/bin/env bash
# Validate the vimrc, the YAML plan, and every shell file in the repo.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failures=0

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  failures=$((failures + 1))
}

pass() {
  printf 'ok: %s\n' "$*"
}

check_shell_syntax() {
  local file rel
  while IFS= read -r file; do
    rel="${file#"$ROOT"/}"
    if bash -n "$file"; then
      pass "bash -n $rel"
    else
      fail "bash -n $rel"
    fi
  done < <(find "$ROOT" -type f \( -name '*.sh' -o -name 'pre-commit' \))
}

check_yaml() {
  local file="$ROOT/config/hooks.yml"
  if [ ! -f "$file" ]; then
    fail "missing config/hooks.yml"
    return 0
  fi
  if python3 - "$file" <<'PY'
import sys
from pathlib import Path

path = Path(sys.argv[1])
text = path.read_text(encoding="utf-8")
problems = []
if "\t" in text:
    problems.append("tab character in yaml")
if "hooks:" not in text:
    problems.append("missing hooks section")
if "pre-commit:" not in text:
    problems.append("missing pre-commit entry")
for line in text.splitlines():
    stripped = line.strip()
    if stripped and not stripped.startswith("#") and ":" not in stripped and not stripped.startswith("-"):
        problems.append("unexpected line: " + stripped)
for problem in problems:
    print("detail: " + problem, file=sys.stderr)
sys.exit(1 if problems else 0)
PY
  then
    pass "config/hooks.yml structure"
  else
    fail "config/hooks.yml structure"
  fi
}

check_vimrc() {
  local file="$ROOT/.vimrc" setting
  for setting in "set number" "set relativenumber" "set autoindent" "set expandtab" "set shiftwidth=4"; do
    if grep -qE "^${setting}$" "$file"; then
      pass ".vimrc contains ${setting}"
    else
      fail ".vimrc missing ${setting}"
    fi
  done
}

check_hooks_executable() {
  local hook="$ROOT/hooks/pre-commit"
  if [ -x "$hook" ]; then
    pass "hooks/pre-commit is executable"
  else
    fail "hooks/pre-commit is not executable"
  fi
}

check_shell_syntax
check_yaml
check_vimrc
check_hooks_executable

if [ "$failures" -ne 0 ]; then
  printf '%d check(s) failed\n' "$failures" >&2
  exit 1
fi
printf 'all checks passed\n'
