# Terminal setup

A portable zsh and Starship setup based on the existing laptop configuration. The optional Homebrew bundle adds fzf, fd, eza, bat, ripgrep, zoxide, direnv, lazygit, lazydocker, k9s, yazi, btop, Markless, Poppler (including pdftoppm) and zsh plugins. On macOS it also installs JetBrains Mono Nerd Font. The shell still works when these tools are absent. fnm, pyenv and SDKMAN are detected if installed separately.

## Install

Clone this repository to its permanent location, then run:

```bash
./terminal/install.sh --with-brew
```

Homebrew must already be installed and on PATH. Omit `--with-brew` to install only the configuration, for example on Linux or on a machine where tools are managed separately. Start a new login shell afterwards. The installer does not install Homebrew or change your login shell.

On macOS, `./terminal/install.sh` adds iTerm server profiles and [enables key repeat for Vim](vim/README.md#macos-holding-a-key-should-repeat) in iTerm2 and IntelliJ. It removes the global press-and-hold override so other apps use the macOS default or their own settings. The installer backs up changed preferences and preserves faster repeat timings. Fully quit and reopen affected apps after installation.

Select **JetBrainsMono Nerd Font** in your terminal application after installation. The font cask is skipped on Linux. Install a Nerd Font using your distribution or terminal host instead.

The installer links `.zprofile`, `.zshrc`, `${XDG_CONFIG_HOME:-~/.config}/starship.toml`, `lazygit/config.yml`, `~/.vimrc`, `~/.ideavimrc` and `~/.vim/shared.vim` to this repository. Existing files or links are moved to a uniquely named directory under `~/.terminal-setup-backups/`; the directory is printed when used. Repeating the command leaves already-correct links alone. Keep the clone in place: moving or deleting it breaks the links. To restore, remove the relevant link and move the corresponding backup file back to its original location.

Use `~/.zprofile.local` for machine-specific login environment and `~/.zshrc.local` for interactive settings. These files are sourced if present and are not managed by the installer. Keep credentials and machine-specific settings there, not in this repository. Set `XDG_CONFIG_HOME` before running the installer if you use a non-default config directory; the same value must be available in your shell environment.

Login shells set `JAVA_HOME` to `$SDKMAN_DIR/candidates/java/current` and prepend its `bin` directory to `PATH` when that Java installation exists. This also covers non-interactive login shells such as `zsh -lc`. SDKMAN is initialized in interactive shells when its startup script is readable. `SDKMAN_DIR` defaults to `$HOME/.sdkman`; export it in `~/.zprofile.local` to use another installation directory. Initialization provides `sdk` and adds the selected SDKs to `PATH`. `sdk default java <version>` selects Java for future shells; `sdk use java <version>` can still override `JAVA_HOME` and `PATH` for the current interactive shell. See the [SDKMAN usage guide](https://sdkman.io/usage/).

## Coding coach

For a new machine, run `./terminal/install.sh --with-codex`. You can combine
this with `--with-brew`. Plain installation leaves AI settings alone.

On an existing machine, run `./terminal/coaching/setup.sh install` to install
only the Codex preferences. From a new interactive zsh session, run
`coding-coach status` in any project to check the installation. Run
`coding-coach` to print the portable prompt for any AI chat.

The [coaching guide](coaching/README.md) explains how to ask for a hint,
request a review, complete a task or remove the profile. The installer
preserves existing personal files and leaves project configuration alone.

## Diagnose and test

IdeaVim loads `~/.vimrc` first and gives Vim priority when shortcuts conflict with IntelliJ. IntelliJ actions use the Space leader. The installer creates an empty `~/.ideavimrc.local` if missing and preserves existing overrides. Install the IdeaVim plugin separately. See the [Vim setup and review](vim/README.md) for shortcuts, macOS key repeat, local overrides and verification.

Run `./terminal/doctor.sh` after installation in a new shell. It checks managed links, macOS key repeat, tool availability, zsh syntax, Starship prompt rendering and the lazygit config directory. Missing tools and a mismatched lazygit directory are warnings. Incorrect managed links or keyboard preferences and syntax or prompt errors cause a non-zero exit. Starship may fall back to defaults for some invalid configuration values, so rendering alone does not validate every setting. `STARSHIP_CONFIG` or `LG_CONFIG_FILE` overrides can change what your interactive session uses.

Run `./terminal/tests/install.sh` to test installation, backups, repeated execution, manual restore and doctor failure in an isolated temporary home. Tests use a stand-in for `defaults` so they leave your macOS preferences alone. The tests also run as part of `./scripts/check.sh`.

The shell runs the zsh completion security audit at each startup; zsh may prompt if it finds insecure completion directories. Resolve the reported ownership or permissions before accepting completion files.

## Tool guide

Run `terminal-help` in a new interactive zsh session for a short guide to the available commands and shortcuts. You can also read [GUIDE.txt](./GUIDE.txt) directly. Press `q` to exit the pager.

Use `markless README.md` to read Markdown in the terminal. [Markless](https://github.com/jvanderberg/markless) displays inline math as Unicode and renders `$$...$$` equations as images in terminals such as iTerm2. Press `q` to quit.

The [Homebrew bundle](Brewfile) installs Markless via Cargo. The first build can take several minutes. The managed login shell adds `~/.cargo/bin` to `PATH` when that directory exists.

Yazi uses Poppler for PDF previews. The terminal must also support an image preview protocol; support depends on your terminal and environment. See [Yazi image preview documentation](https://yazi-rs.github.io/docs/image-preview/) if previews do not appear.

## Prompt and interfaces

On macOS, iTerm uses [automatic server profiles](config/iterm2/README.md): the same blue background for all SSH destinations and your original appearance when you return to the local shell. Git commands and standard Git-over-SSH transports use your default appearance. The installer adds one Dynamic Profiles file, preserving your existing Default profile. The zsh configuration loads iTerm's installed or bundled shell integration when available; other terminals skip it. iTerm 3.6 or newer is required for matching SSH command lines without installing shell integration on servers.

Starship shows the directory, Git state, detected Go, Node and Python versions, package and Docker context, Kubernetes and AWS context, slow commands and the last command status. The prompt and lazygit use Nerd Font glyphs; select a Nerd Font in your terminal for correct rendering. Kubernetes context is enabled, so check it before running cluster commands. The Vue indicator checks `package.json` for a Vue dependency.

fzf provides Ctrl-T for files, Ctrl-R for history and Alt-C for directories. `z` uses zoxide for directory navigation. The additional terminal interfaces use their defaults:

- `lazygit`: inspect and manage Git changes in a repository.
- `lazydocker`: inspect Docker containers, images and logs; requires a running Docker-compatible engine.
- `k9s`: navigate Kubernetes resources using your current kubeconfig and context.
- `yazi`: browse files and previews.
- `btop`: inspect system resource usage and processes.

Configuration is intentionally small; adjust the tracked files to propagate changes to other machines.
