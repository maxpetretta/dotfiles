# dotfiles

This repo contains configuration files that match my current Mac setup. Packages are managed using [homebrew](https://brew.sh/), the terminal is Rex, and the primary shell is [fish](https://fishshell.com/). bash is installed as well.

## New Mac

On a fresh Mac, run:

```
curl -fsSL https://raw.githubusercontent.com/maxpetretta/dotfiles/master/bootstrap | bash
```

`bootstrap` installs Homebrew (which installs the Xcode command line tools) and the Claude Code and Amp CLIs, clones this repo to `~/dev/dotfiles` (Rex's home LaunchAgent expects that path), asks you to sign in to the App Store so `mas` can install the App Store apps, runs `./install`, makes fish the login shell, and applies the macOS settings in `scripts/macos-defaults`; the first time on a Mac, that unpins every Dock app, leaving Finder, Downloads and Trash, and a marker in `~/.local/state/dotfiles` keeps later runs from unpinning apps you've added. Then it asks you to sign in to 1Password and:

- restores secret files from 1Password (`scripts/restore-secrets`). The terminal must be allowed to read 1Password's data: if `op` reports "No accounts configured" with the app integration on, turn on "Data shared by 1Password" for the terminal in System Settings → Privacy & Security → Files & Folders (or give it Full Disk Access), then quit and reopen the terminal. Bootstrap detects this, skips the restore and says so: each is a Document in the Personal vault tagged `dotfiles-secret` and titled with its path under `~`, so this repo never names them. `scripts/save-secrets <file>` adds one; `scripts/save-secrets` with no arguments updates every saved file from this Mac
- installs the licensed fonts in iCloud Drive's `Documents/03 Resources/Fonts`, and opens the newest `Documents/Raycast*.rayconfig` export so Raycast can import it (`scripts/restore-icloud`; needs Desktop & Documents in iCloud)
- signs in to `gh`, Claude Code, Codex, Cursor, Amp and the Antigravity CLI, skipping any already signed in (`scripts/sign-in`)
- starts Tailscale, which needs root, so it asks for your password, then opens a sign-in link
- lets your Macs SSH into each other (`scripts/authorized-keys`): it adds every key your GitHub account lists (`github.com/maxpetretta.keys`) to `~/.ssh/authorized_keys`, then puts this Mac's key on the account, asking `gh` for the `admin:public_key` scope the first time. It never removes a key; it lists the ones GitHub doesn't know for you to keep or delete. Run it on each Mac after a key changes. Any key on the account can log in to your Macs, and each Mac's key can push to GitHub
- installs Orchard, Rex and Foqos from their Sparkle update feeds, checking each download is notarized and signed by the expected developer (`scripts/install-sparkle-app`); none is on Homebrew or the App Store
- asks for an old Mac to copy from (a Tailscale address or `name.local`; Return skips). It needs Remote Login on the old Mac and this Mac's key in its `~/.ssh/authorized_keys`: pull the dotfiles there and run `scripts/authorized-keys`. `scripts/copy-dev` copies `~/dev` with Homebrew's rsync, leaving out dependencies and build output (`node_modules`, `.build`, `DerivedData`, `target`, `dist`, `build`) and the scratch folders listed in the script, then copies every file git tracks inside those build folders so each repo and worktree arrives whole. It never replaces a file already here. Then `scripts/copy-app-settings` copies the preferences and Application Support folders of the apps in `.config/old-mac/apps`, quitting and reopening each, without caches, logs or anything over 1 GB. Those files can hold licenses and keys; they go Mac to Mac and never into this repo. Ardia's site sign-ins don't carry over (their key stays in the old Mac's keychain), and neither do its extensions, pinned tabs or startup page: Chromium signs those settings per Mac and resets them, so reinstall the extensions from the Chrome Web Store. Once a copy finishes, later runs skip it; `scripts/copy-dev --again` copies again
- installs Memo's adapter runtime from `~/dev/memo` (`scripts/install-memo`), which the Claude Code and Codex hooks and the memo MCP servers run from. The hooks do nothing until it's there
- runs `./install` again, now that `~/dev/claude-codex-cua-mcp` is there for the `codex-computer-use` MCP server
- adds the login items and starts those apps (`scripts/login-items`), now that Orchard and Rex are installed and the copied settings are in place
- checks that Claude Code, Codex, Pi, Amp, OpenCode and the Antigravity CLI each start with their linked config and answer a prompt, listing their MCP servers where they can (`scripts/check-agents`)
- makes Ardia the default browser with `defaultbrowser`; macOS asks you to confirm it in a dialog
- opens the Accessibility and Screen Recording settings for you to approve apps
- asks you to keep `~/dev`, the tool caches (`~/.cache`, `~/.cargo`, `~/.npm`, `~/.bun`, `~/.local`, `~/Library/Caches`), agent state (`~/.claude`, `~/.codex`) and Xcode's DerivedData and simulators out of Spotlight (`scripts/spotlight-exclusions`): it lists the ones Spotlight still indexes and opens Spotlight settings for you to add them under Search Privacy. macOS keeps that list in a file SIP protects even from root with Full Disk Access, and no command changes it

It stops for the steps only you can do, and lists any step that failed at the end. Each script runs again on its own, and so does `bootstrap`.

### After bootstrap

- Log out and back in for the keyboard, trackpad and login shell settings.
- Set up Memo's machine identity, vault and LaunchAgents (`~/dev/memo/docs/MULTI_MACHINE.md`): which Mac projects is a choice bootstrap leaves to you.
- Turn on computer use in the ChatGPT app's Codex settings. That installs Codex Computer Use in `~/.codex/computer-use`, which the `codex-computer-use` MCP server needs.
- Codex automations in `~/.codex/automations` are personal and stay out of this public repo.

## Installation

On a Mac that already has Homebrew and this repo in `~/dev/dotfiles`, run:

```
./install
```

`./install` runs [dotbot](https://github.com/anishathalye/dotbot). It links each path in `install.conf.yaml` into place, sets up the git filters that keep app-written state out of commits, installs any missing Homebrew packages from `.config/homebrew/Brewfile` (App Store apps included), installs the mise tools in `.config/mise/config.toml` along with the global npm packages in `.config/mise/default-npm-packages` (mise installs those only with a new Node version), links OpenCode's binary (mise skips the package's postinstall script), adds Claude Code's user MCP servers, and installs the LaunchAgents in `.config/launchd` that aren't there yet. It's safe to run again. The ac-nosleep agent, which keeps the Mac awake on AC power so local services keep running with the lid closed, runs a Swift helper built from `.config/launchd/ac-nosleep-helper.swift`. `./install` builds it into `~/.local/bin` when it's missing; after changing the source, run `scripts/build-ac-nosleep-helper`, then `launchctl kickstart -k gui/$(id -u)/com.max.ac-nosleep`. Memo's own installer manages its LaunchAgents. The codex-remote agent starts Codex's remote-control daemon at login, since nothing else restarts it after a reboot. It and Memo's agents run their commands through `~/Applications/Agent Host.app`, so macOS asks for privacy permissions once for Agent Host instead of for each tool; approve its prompts the first time each job runs. `./install` builds it from `.config/agent-host` when it's missing. Rebuilding it with `scripts/build-agent-host` gives it a new ad hoc signature, so macOS asks for those permissions again. The display-blackout agent dims the Studio Display to black after 10 idle minutes and restores it on the next input, so the Mac never locks and computer use keeps running; it needs BetterDisplay running, so turn on BetterDisplay's Launch at login. Change `BLACKOUT_IDLE_SECONDS` in its plist to change the delay. The rex-home agent creates a Rex session named `home` at login, with `claude remote-control` serving `~/dev` in its first tab. Rex restores sessions after a reboot without the commands they ran, so the agent replaces a restored `home` unless its remote-control loop is already running. Only one host can serve a folder, so add `~/dev` to the Claude app's excluded Remote Control folders on each Mac, or that tab can't register it. `./install` keeps the agents listed in `disabled` in `scripts/install-launch-agents`, and in a Mac's hosts file, switched off, installed or not. To turn one back on, remove it from that list, then run `launchctl enable gui/$(id -u)/<label>` and `launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/<label>.plist`.

## Per-Mac differences

Every Mac shares one config. A Mac that needs less of it gets a file in `.config/hosts` named for its `scutil --get LocalHostName`, which `./install`'s Homebrew and mise steps, `scripts/install-launch-agents`, `scripts/login-items` and `./snapshot` source through `scripts/host-settings`. It can set `HOMEBREW_BUNDLE_BREW_SKIP`, `HOMEBREW_BUNDLE_CASK_SKIP` and `HOMEBREW_BUNDLE_MAS_SKIP` (Brewfile names or App Store ids, space-separated), `HOMEBREW_BUNDLE_TAP_SKIP`, `MISE_DISABLE_TOOLS`, `host_disabled_agents` (LaunchAgents to keep off, on top of `disabled`) and `host_skip_login_items`. On a Mac with a hosts file, `./snapshot` leaves the Brewfile alone, since a dump there would drop the skipped entries for every Mac.

The Mac mini runs everything. The MacBook Air (`mba15`) does web development and reaches the Mini over Rex and Tailscale; `.config/hosts/mba15.sh` keeps off:

- the iOS tools `asc`, `swiftlint`, `xcodegen`, `xcodebuildmcp` (and its tap) and `periphery` (from mise), and the App Store apps Xcode and TestFlight
- OrbStack, since containers run on the Mini
- the codex-remote and display-blackout LaunchAgents (ac-nosleep stays on)
- Orchard as a login item, since the Orchard home runs on the Mini

Some differences live outside this repo and are set by hand on the MacBook: Memo's nightly job is off (the Mini is its projector; the MacBook still runs the SessionEnd hooks, `memo-worker` and `memo-obsidian-sync`), the Claude app doesn't connect new sessions to Remote Control, and Screen Sharing is off. Remote Login stays on there, because Rex connects over SSH.

## Updating

`./snapshot` saves the Homebrew package list, global npm packages, the Raycast extension list, Cursor settings and extensions, Codex computer-use approvals, and Antigravity CLI settings back into this repo. The Antigravity CLI replaces its settings.json when it saves a change (from `/model`, `/config` or trusting a folder), which breaks the link, so `./snapshot` copies the file back and links it again. Run it after changing the setup, check the diff for anything private (this repo is public), and commit the result.
