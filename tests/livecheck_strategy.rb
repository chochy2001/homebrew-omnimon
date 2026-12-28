# Run with `brew ruby`: reads the cask through Homebrew and checks its livecheck.
# Without one, Homebrew reads every upstream git tag, including tags whose
# release is still a draft (no DMG yet) and prerelease tags.
livecheck = Cask::CaskLoader.load(ARGV.fetch(0)).livecheck

abort "livecheck strategy must be :github_latest" if livecheck.strategy != :github_latest
abort "livecheck url must be :url" if livecheck.url != :url
