# iTerm server colours

This uses iTerm's built-in [Automatic Profile Switching](https://iterm2.com/documentation-automatic-profile-switching.html) and [Dynamic Profiles](https://iterm2.com/documentation-dynamic-profiles.html). There is no SSH wrapper, background daemon, or replacement for your default profile.

Run `./terminal/install.sh` on macOS, then open a new iTerm tab to load the updated zsh configuration. The installer links `server-profiles.json` as `~/Library/Application Support/iTerm2/DynamicProfiles/janhaesen-servers.json`. iTerm watches this directory and reloads profiles when its contents change. Existing files at that exact destination are backed up; other profiles are retained.

| Session | Appearance |
| --- | --- |
| Local shell | Your existing profile |
| Any SSH destination, including `ssh proxmox` | Dark blue background, blue tab, `SSH` badge |
| Git commands and standard Git-over-SSH transports | Default profile appearance, without an SSH badge |

The **SSH - Remote** profile inherits unspecified settings, including fonts, key bindings and ANSI colours, from your default profile. Background and tab colours are set for both light and dark appearances because your current profile uses separate settings for each. The **Local - Git** exception profile inherits your default appearance and adds no colours or badge.

## Detection and automatic return

iTerm 3.6+ matches job rules against the foreground command line. The shared SSH profile matches `&*ssh *`, covering `ssh`, `/usr/bin/ssh` and `it2ssh`, regardless of hostname, username, SSH options or a command supplied after the destination. There are no host-specific rules.

Git fetch/clone, push and archive can start SSH with `git-upload-pack`, `git-receive-pack` or `git-upload-archive` as the remote command. Git LFS uses `git-lfs-*` commands. The Git exception matches these transport names and foreground `git` commands. Its explicit wildcard hostname adds match priority over the SSH-only rule, so Git operations use the default profile appearance. These are command-line text matches, not process ancestry checks; custom transports without these command names may need another exception. The exception inherits the default profile, which can differ from a custom profile you manually opened.

Rules are not sticky: when no rule matches, iTerm restores the profile the session started with. Start in your normal local profile to get the intended local appearance after disconnecting. Ordinary SSH needs no remote dotfile changes for command-line detection. Nested SSH sessions, detached SSH (`ssh -f`), and tmux/screen panes need extra care: plain SSH only exposes the outer SSH process to the local iTerm session. With [SSH Integration](https://iterm2.com/documentation-shell-integration.html), `it2ssh host` can provide remote shell metadata, but it can upload helper files to that host; it is optional.

The zsh configuration loads shell integration from `~/.iterm2_shell_integration.zsh` if installed, otherwise from the iTerm app bundle. It runs only in iTerm, skips already-loaded integration, and requires no download. Other terminal applications retain their normal behavior.

## Change the colour or Git exceptions

Edit `server-profiles.json` in this repository. New servers need no configuration: all matching SSH commands use the same profile. Add any custom Git transport commands to the `Bound Hosts` list in **Local - Git**, using the same `*&*command-name*` format. Avoid equal-scoring rules for the same command in two different profiles; iTerm can choose either profile when scores tie.

Colour components are sRGB numbers between 0 and 1. Update `Background Color`, `Background Color (Dark)` and `Background Color (Light)` together, and likewise the three tab colours. You can also use **Settings → Profiles → Colours** to experiment, but persist changes in this JSON file: Dynamic Profiles changes made in iTerm's UI are not written here.

No server addresses are stored in this configuration. The installer manages only `janhaesen-servers.json`.

## Verify or remove

Run `./terminal/doctor.sh` to check the link and property-list format. In a new iTerm tab, confirm that **Settings → Profiles** lists **SSH - Remote** and **Local - Git**, connect to any server, then disconnect with `exit`. Verify the same blue appearance for different destinations and the default appearance during `git fetch` over SSH. Actual switching should be checked in iTerm; a valid JSON file alone cannot prove runtime detection.

To remove this feature, remove the `janhaesen-servers.json` symlink and restore any `iterm2-servers.json` backup to that destination. Open a new tab in your original profile. To stop loading shell integration, remove its block from `terminal/zshrc`; iTerm may also load it independently if **Load shell integration automatically** is enabled in the profile settings.
