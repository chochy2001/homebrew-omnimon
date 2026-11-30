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

If macOS Gatekeeper blocks the app on first launch, remove the quarantine attribute:

```bash
sudo xattr -rd com.apple.quarantine /Applications/OmniMon.app
```

## Upstream

- Source repository and releases: [CAPDESIS/omnimon](https://github.com/CAPDESIS/omnimon)
- Cask definition: [`Casks/omnimon.rb`](Casks/omnimon.rb)
