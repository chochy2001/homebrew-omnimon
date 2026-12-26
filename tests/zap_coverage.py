"""Compares the zap stanza Homebrew loaded with what OmniMon leaves on macOS.

Reads `brew info --cask --json=v2` from stdin. The match is exact because zap
removes user files: adding or dropping an entry has to be done here too.
Paths come from CAPDESIS/omnimon (bundle id com.omnimon.desktop, product name
OmniMon, tools/macos-memory-guard/install-memory-guard.sh).
"""

import json
import sys

EXPECTED = {
    "launchctl": {
        "com.omnimon.memory-guard",
    },
    "trash": {
        # Desktop app and CLI.
        "~/.config/macmon",
        "~/.local/share/macmon",
        "~/Library/Application Support/com.omnimon.desktop",
        "~/Library/Caches/com.omnimon.desktop",
        "~/Library/Logs/com.omnimon.desktop",
        "~/Library/Preferences/com.omnimon.desktop.plist",
        "~/Library/Saved Application State/com.omnimon.desktop.savedState",
        "~/Library/WebKit/com.omnimon.desktop",
        # Written by the in-app "Auto-start" setting.
        "~/Library/LaunchAgents/OmniMon.plist",
        # Optional memory guard.
        "~/Library/LaunchAgents/com.omnimon.memory-guard.plist",
        "~/.config/omnimon/memory-guard.conf",
        "~/.local/bin/omnimon-memory-guard",
        "~/.local/lib/omnimon-memory-guard",
        "~/.local/state/omnimon-memory-guard",
    },
    "rmdir": {
        "~/.config/omnimon",
    },
}


def as_set(value):
    return {value} if isinstance(value, str) else set(value)


def main():
    (cask,) = json.load(sys.stdin)["casks"]
    actual = {}
    for artifact in cask["artifacts"]:
        for stanza in artifact.get("zap", []):
            for directive, value in stanza.items():
                actual.setdefault(directive, set()).update(as_set(value))

    problems = []
    for directive in sorted(EXPECTED.keys() | actual.keys()):
        expected = EXPECTED.get(directive, set())
        found = actual.get(directive, set())
        problems += [f"missing zap {directive}: {path}" for path in sorted(expected - found)]
        problems += [f"unexpected zap {directive}: {path}" for path in sorted(found - expected)]

    if problems:
        sys.exit("\n".join(problems))
    print(f"zap covers {sum(map(len, EXPECTED.values()))} entries")


if __name__ == "__main__":
    main()
