#!/usr/bin/env bash
# Bootstrap a fresh Mac once. Never replace or update a working Pi checkout.
set -euo pipefail
[[ $(uname -s) == Darwin ]] || exit 0
base="$HOME/code/KaviiSuri"
repo="$base/pi-jama"
remote=https://github.com/KaviiSuri/pi-jama.git
if [[ -e "$base/pi-roam-setup" && ! "$base/pi-roam-setup" -ef "$repo" ]]; then
  echo 'Separate pi-roam-setup found. Migrate it to pi-jama before bootstrapping.' >&2
  exit 0
fi
if [[ ! -e "$repo" ]]; then
  mkdir -p "$base"
  git clone --branch main "$remote" "$repo"
  git -C "$repo" rev-parse HEAD > "$repo/.git/pi-jama-pending"
fi
[[ -f "$repo/.git/pi-jama-pending" ]] || exit 0
cd "$repo"
revision=$(cat .git/pi-jama-pending)
[[ $(git remote get-url origin) == "$remote" && $(git rev-parse HEAD) == "$revision" && -z $(git status --porcelain) ]] || {
  echo 'pi-jama checkout changed; review it and run ./setup manually.' >&2
  exit 0
}
if [[ ! -d '/Applications/Pi Roam.app' ]] || ! command -v mise >/dev/null || ! command -v claude >/dev/null || ! gh auth status >/dev/null 2>&1; then
  echo 'pi-jama: install Pi Roam, mise, Claude Code and gh, sign in and rerun chezmoi apply.' >&2
  exit 0
fi
./setup
rm -f .git/pi-jama-pending
