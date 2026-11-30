# dotfiles

This repo contains configuration files that match my current Mac setup. Packages are managed using [homebrew](https://brew.sh/), the terminal is Rex, and the primary shell is [fish](https://fishshell.com/). bash is installed as well.

## New Mac

On a fresh Mac, run:

```
curl -fsSL https://raw.githubusercontent.com/maxpetretta/dotfiles/master/bootstrap | bash
```

`bootstrap` installs Homebrew (which installs the Xcode command line tools) and the Claude Code CLI, clones this repo to `~/dev/dotfiles` (Rex's home LaunchAgent expects that path), asks you to sign in to the App Store so `mas` can install the App Store apps, runs `./install`, makes fish the login shell, and applies the macOS settings in `scripts/macos-defaults`. It's safe to run again.

### After bootstrap

These aren't in the repo, because they're secrets, licensed or app-managed:

- Sign in to 1Password, then `gh auth login`, Claude Code, Codex, Cursor, Amp and the rest.
- Secrets: `~/.ssh`, `~/.config/fish/secrets.fish`, `~/.npmrc`, `~/.config/gh/hosts.yml`. Copy them from the old Mac or 1Password.
- Raycast keeps its settings (hotkeys, aliases, quicklinks, snippets, AI settings) in an encrypted database. On the old Mac, run Raycast's Export Settings & Data and import the `.rayconfig` on the new one, or turn on Cloud Sync. `.config/raycast/extensions.txt` lists the Store extensions.
- Copy `~/dev`. `~/dev/claude-codex-cua-mcp`, which the `codex-computer-use` MCP server runs from, isn't a git repo; run `scripts/install-claude-mcp` again once it's there.
- Run the Memo, Orchard and Rex installers; they set up their own hooks, skills, MCP servers and LaunchAgents.
- Licensed fonts in `~/Library/Fonts`, such as Berkeley Mono, aren't in the Brewfile.
- mise skips OpenCode's postinstall, which links its binary; run it by hand (see `.config/mise/config.toml`).
- Codex automations in `~/.codex/automations` are personal and stay out of this public repo.

## Installation

On a Mac that already has Homebrew and this repo in `~/dev/dotfiles`, run:

```
./install
```

`./install` runs [dotbot](https://github.com/anishathalye/dotbot). It links each path in `install.conf.yaml` into place, sets up the git filters that keep app-written state out of commits, installs any missing Homebrew packages from `.config/homebrew/Brewfile` (App Store apps included), installs the mise tools in `.config/mise/config.toml` along with the global npm packages in `.config/mise/default-npm-packages` (mise installs those only with a new Node version), adds Claude Code's user MCP servers, and installs the LaunchAgents in `.config/launchd` that aren't there yet. It's safe to run again. The ac-nosleep agent, which keeps the Mac awake on AC power so local services keep running with the lid closed, runs a Swift helper built from `.config/launchd/ac-nosleep-helper.swift`. `./install` builds it into `~/.local/bin` when it's missing; after changing the source, run `scripts/build-ac-nosleep-helper`, then `launchctl kickstart -k gui/$(id -u)/com.max.ac-nosleep`. Memo's own installer manages its LaunchAgents. The Cursor worker agent registers each git checkout directly under `~/dev`. It needs `cursor-agent login` once before it stays up. The first start installs Cursor Computer Use; grant it Accessibility and Screen Recording in System Settings → Privacy & Security (Cursor Computer Use, not Terminal). The display-blackout agent dims the Studio Display to black after 10 idle minutes and restores it on the next input, so the Mac never locks and computer use keeps running; it needs BetterDisplay running, so turn on BetterDisplay's Launch at login. Change `BLACKOUT_IDLE_SECONDS` in its plist to change the delay. `./install` keeps the agents listed in `disabled` in `scripts/install-launch-agents` switched off, installed or not: rex-home, because the Claude app serves `~/dev` over Remote Control and only one host can serve a folder, and cursor-worker. To turn one back on, remove it from that list, then run `launchctl enable gui/$(id -u)/<label>` and `launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/<label>.plist`. For rex-home, first add `~/dev` to the Claude app's excluded Remote Control folders, or its `claude remote-control` session can't register the folder.

## Updating

`./snapshot` saves the Homebrew package list, global npm packages, the Raycast extension list, Cursor settings and extensions, Codex computer-use approvals, and Antigravity CLI settings back into this repo. The Antigravity CLI replaces its settings.json when it saves a change (from `/model`, `/config` or trusting a folder), which breaks the link, so `./snapshot` copies the file back and links it again. Run it after changing the setup, check the diff for anything private (this repo is public), and commit the result.
