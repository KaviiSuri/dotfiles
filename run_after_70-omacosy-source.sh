#!/usr/bin/env bash

set -euo pipefail

# Make sure the omacosy source checkout exists. This only clones: it never
# pulls, and never applies or enables components. omacosy's adoption contract
# forbids desktop lifecycle operations from chezmoi hooks so that a normal
# `chezmoi apply` cannot restart the window manager, bar, or services. Adopting
# components is an explicit step: run `omacosy-adopt`.
#
# A plain run_after_ (not run_once_) so a clone that failed because the
# github-personal key was not set up yet is retried on the next apply.

repo="${OMACOSY_REPO:-$HOME/Code/KaviiSuri/omacosy}"
remote='git@github-personal:KaviiSuri/omacosy.git'

if [[ $(uname -s) != Darwin ]]; then
  exit 0
fi

if [[ -d "$repo/.git" ]]; then
  exit 0
fi

if [[ -e "$repo" ]]; then
  echo "omacosy: $repo exists but is not a git clone; leaving it alone" >&2
  exit 0
fi

mkdir -p "$(dirname "$repo")"
if ! git clone "$remote" "$repo"; then
  echo "omacosy: clone failed (is ~/.ssh/config's github-personal key in place?); will retry on next chezmoi apply" >&2
  exit 0
fi

echo "omacosy: cloned to $repo. Run 'omacosy-adopt' to plan components, then 'omacosy-adopt apply'."
