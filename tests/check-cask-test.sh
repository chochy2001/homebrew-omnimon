#!/usr/bin/env bash
# Proves the gate fails: each case breaks a copy of the cask and expects
# scripts/check-cask.sh to reject it for that reason.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
failed=0

expect_rejected() {
  local name="$1" expected="$2" edit="$3"
  sed -E "$edit" "$root/Casks/omnimon.rb" >"$work/omnimon.rb"
  if cmp -s "$root/Casks/omnimon.rb" "$work/omnimon.rb"; then
    echo "FAIL $name: the edit did not change the cask"
    failed=1
  elif "$root/scripts/check-cask.sh" "$work/omnimon.rb" >"$work/output" 2>&1; then
    echo "FAIL $name: the check accepted a broken cask"
    failed=1
  elif ! grep -qF -- "$expected" "$work/output"; then
    echo "FAIL $name: rejected, but without '$expected'"
    cat "$work/output"
    failed=1
  else
    echo "ok $name"
  fi
}

expect_rejected "invalid checksum" "sha256" \
  's/^  sha256 ".*"$/  sha256 "abc"/'
expect_rejected "string macOS requirement" "Homebrew/OSDependsOn" \
  's/^  depends_on macos: :ventura$/  depends_on macos: ">= :ventura"/'
expect_rejected "dropped zap path" "missing zap trash: ~/Library/WebKit/com.omnimon.desktop" \
  '/Library\/WebKit\/com\.omnimon\.desktop/d'
expect_rejected "memory guard left running" "missing zap launchctl: com.omnimon.memory-guard" \
  's/launchctl: "com\.omnimon\.memory-guard"/launchctl: "com.omnimon.other"/'
expect_rejected "no livecheck" "livecheck strategy must be :github_latest" \
  '/^  livecheck do$/,/^  end$/d'
expect_rejected "livecheck over git tags" "livecheck strategy must be :github_latest" \
  's/^    strategy :github_latest$/    strategy :git/'
expect_rejected "livecheck away from the download" "livecheck url must be :url" \
  's/^    url :url$/    url :homepage/'

exit "$failed"
