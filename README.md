# minimal-vimrc

A small, readable vimrc plus a git hook installer. The goal is a setup you
can read in one sitting: line numbers, predictable indentation, and a
pre-commit hook that keeps whitespace noise out of commits.

## What it does

- Turns on absolute line numbers and relative numbers for quick jumps.
- Uses four-space indentation by default, two spaces for YAML and shell files.
- Expands tabs except in Makefiles, where tabs are syntax.
- Keeps backup and undo files under ~/.vim instead of next to sources.
- Installs hooks from hooks/ into .git/hooks without overwriting unrelated ones.

## Install

```sh
git clone https://github.com/vster1/minimal-vimrc.git
cd minimal-vimrc
./install.sh --dry-run   # print the planned links first
./install.sh
```

The installer is idempotent. Running it twice leaves the same links in place.

## Hook configuration

config/hooks.yml lists which hooks to install and which whitespace rules the
pre-commit hook enforces:

```yaml
hooks:
  pre-commit:
    enabled: true
    checks:
      - trailing-whitespace
      - tabs-in-yaml
```

## Edge cases

- An existing ~/.vimrc is moved to ~/.vimrc.bak once, then reused on later runs.
- Hooks not listed in the YAML plan are left untouched.
- --dry-run never writes, so it is safe on a machine you do not own.
- A missing git checkout only skips hook installation, not the vimrc link.

## Tests

```sh
bash scripts/check.sh
```

The check script runs bash -n on every shell file, inspects the YAML plan
structure with the Python standard library, and asserts the vimrc still
contains the settings this README promises.
