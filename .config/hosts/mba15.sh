# shellcheck shell=sh disable=SC2034 # sourced by scripts/host-settings
# MacBook Air (mba15): web development and remoting into the Mac mini, which runs iOS development,
# Memo's nightly projection and the remote-access services. Sourced by ./install's Homebrew and mise steps,
# scripts/install-launch-agents, scripts/login-items and ./snapshot, keyed by `scutil --get LocalHostName`.
# Values are space-separated.

# iOS tools and App Store apps the Mini keeps (Brewfile names; App Store ids: Xcode, TestFlight), and
# the iOS tools mise installs
HOMEBREW_BUNDLE_TAP_SKIP="getsentry/xcodebuildmcp"
HOMEBREW_BUNDLE_BREW_SKIP="asc swiftlint xcodegen getsentry/xcodebuildmcp/xcodebuildmcp"
HOMEBREW_BUNDLE_MAS_SKIP="497799835 899247664"
# OrbStack: containers run on the Mini
HOMEBREW_BUNDLE_CASK_SKIP="orbstack"
MISE_DISABLE_TOOLS="periphery"
export HOMEBREW_BUNDLE_TAP_SKIP HOMEBREW_BUNDLE_BREW_SKIP HOMEBREW_BUNDLE_MAS_SKIP HOMEBREW_BUNDLE_CASK_SKIP \
  MISE_DISABLE_TOOLS

# LaunchAgents kept off here as well as the shared list in scripts/install-launch-agents: the Mini
# serves Codex remote control and the always-on services, and the laptop has no Studio Display to
# black out or reason to stay awake on power
host_disabled_agents="com.max.ac-nosleep com.max.codex-remote com.max.display-blackout"

# Login items to leave out: the Orchard home runs on the Mini
host_skip_login_items="Orchard"
