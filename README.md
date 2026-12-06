# homebrew-omnimon

Homebrew Cask tap for [OmniMon](https://github.com/CAPDESIS/omnimon), a cross-platform system monitor, process manager, and AI assistant.

## Requirements

- macOS 13 (Ventura) or later (Universal binary)
- [Homebrew](https://brew.sh/)

## Installation

```bash
brew tap chochy2001/omnimon
brew install --cask omnimon
```

Or install directly without adding the tap separately:

```bash
brew install --cask chochy2001/omnimon/omnimon
```

## Upgrade

```bash
brew upgrade --cask omnimon
```

## Uninstall

Remove the application bundle:

```bash
brew uninstall --cask omnimon
```

To also remove configuration, local data, caches, and preferences (`zap`):

```bash
brew uninstall --zap --cask omnimon
```

## Troubleshooting

OmniMon's current macOS release is not yet signed and notarized. If Gatekeeper blocks it, keep the quarantine protection in place and wait for a signed and notarized release.

## Upstream

- Source repository and releases: [CAPDESIS/omnimon](https://github.com/CAPDESIS/omnimon)
- Cask definition: [`Casks/omnimon.rb`](Casks/omnimon.rb)
