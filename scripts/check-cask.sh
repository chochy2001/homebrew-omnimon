#!/usr/bin/env bash
# Loads the cask through Homebrew itself and fails on livecheck, style, audit or zap gaps.
# Homebrew only audits casks that live in a tap, so it uses a temporary one.
# Usage: scripts/check-cask.sh [path/to/omnimon.rb]
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cask="${1:-$root/Casks/omnimon.rb}"
brew="${BREW:-brew}"
export HOMEBREW_NO_AUTO_UPDATE=1

user="omnimon-check"
tap="$user/run$$"
tap_dir="$("$brew" --repository)/Library/Taps/$user/homebrew-run$$"
if [[ -e "$tap_dir" ]]; then
  echo "refusing to reuse $tap_dir" >&2
  exit 1
fi

# Homebrew refuses to load casks from untrusted third party taps.
has_trust=0
if "$brew" command trust >/dev/null 2>&1; then
  has_trust=1
fi

cleanup() {
  if [[ "$has_trust" == 1 ]]; then
    "$brew" untrust "$tap" >/dev/null 2>&1 || echo "could not untrust $tap" >&2
  fi
  rm -rf "$tap_dir"
  if [[ -d "${tap_dir%/*}" && -z "$(ls -A "${tap_dir%/*}")" ]]; then
    rmdir "${tap_dir%/*}"
  fi
}
trap cleanup EXIT

mkdir -p "$tap_dir/Casks"
cp "$cask" "$tap_dir/Casks/omnimon.rb"
if [[ "$has_trust" == 1 ]]; then
  "$brew" trust "$tap"
fi

"$brew" ruby -- "$root/tests/livecheck_strategy.rb" "$tap/omnimon"
"$brew" style "$tap/omnimon"
"$brew" audit --cask --strict "$tap/omnimon"
"$brew" info --cask --json=v2 "$tap/omnimon" | python3 -I "$root/tests/zap_coverage.py"
