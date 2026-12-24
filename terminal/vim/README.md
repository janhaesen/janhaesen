# Vim and IntelliJ IdeaVim

Run `./terminal/install.sh` from the repository root. It backs up existing files and links `~/.vimrc`, `~/.ideavimrc` and `~/.vim/shared.vim`. Existing contents of `~/.vim/` are retained. Vim and IdeaVim load the same shared settings; only terminal Vim loads terminal options, indentation defaults and persistent undo. No Vim plugin manager or extra Vim plugins are required.

In IntelliJ, install **IdeaVim** under **Settings → Plugins** if needed, and enable **Tools → Vim**. Restart the IDE after first installation. For later config changes, run `:source ~/.ideavimrc`; in terminal Vim, run `:source ~/.vimrc`.

Use `~/.vimrc.local` for terminal-only adjustments and `~/.ideavimrc.local` for IDE-only adjustments. These optional files load last and are not managed by the installer. To customize both editors, edit `shared.vim` here. IntelliJ retains its project code style and EditorConfig indentation; terminal Vim keeps the previous four-space fallback, with filetype plugins and project configuration able to override it.

## Review of the previous configuration

- The existing `~/.vimrc` was a 2021 example config, with useful search, mouse, syntax and indentation defaults. No `~/.ideavimrc` existed, so IntelliJ did not share these choices.
- `set notimeout` could leave an incomplete mapping waiting indefinitely. Mappings now time out after 700 ms; terminal escape sequences have a separate 100 ms timeout. These options do not control macOS key repeat.
- `map Y y$` was recursive and applied to more modes than necessary. `nnoremap Y y$` preserves the old Normal-mode behavior.
- Search now previews matches while typing. Relative line numbers and a five-line scroll margin help with motions such as `5j` and `3k`. The current line still shows its absolute line number.
- Terminal Vim now retains undo history across sessions and stores swap/undo files under private `~/.vim/state/` directories. Swap recovery and save confirmation remain enabled. Modelines are disabled; no automatic whitespace cleanup or save hooks modify files.
- Clipboard operations are explicit (`"+` register), so ordinary deletes and yanks retain Vim's usual register behavior. The installed macOS Vim supports the system clipboard; on another platform it requires a clipboard-enabled Vim.

## macOS: holding a key should repeat

On macOS, `./terminal/install.sh` disables the press-and-hold accent picker in iTerm2 and IntelliJ so held keys repeat in Vim and IdeaVim. This applies throughout both apps. The installer enables the accent picker globally and leaves other apps' overrides and IdeaVim's own configuration files alone.

| Preference | Scope | Installed value |
| --- | --- | --- |
| `ApplePressAndHoldEnabled` | Global | `true` |
| `ApplePressAndHoldEnabled` | iTerm2 (`com.googlecode.iterm2`) and IntelliJ (`com.jetbrains.intellij`) | `false` |
| `KeyRepeat` | Global | `2`, or your existing faster value |
| `InitialKeyRepeat` | Global | `20`, or your existing shorter delay |

Rerunning the installer restores the accent picker if an earlier installation disabled it globally. Repeat timings still apply system-wide. For example, the installer keeps an initial delay of `15` and reduces a delay of `120` to `20`. Quit and reopen affected apps after a change. If macOS keeps the old timing, log out and back in.

### Restore keyboard preferences

Before changing a preference, the installer records its domain, key and previous value in `macos-key-repeat.txt` in the printed backup directory under `~/.terminal-setup-backups/`. Only changed preferences appear in the file. Reinstalling with the same values leaves the original backup intact.

Restore each entry using its recorded domain and key. For an `unset` entry, use `defaults delete`. For a previous boolean of `1` or `0`, use `-bool true` or `-bool false`. Restore timings with `-int`. For example, if the global preference was unset, IntelliJ had `1` and the old repeat speed was `5`, run

```bash
defaults delete -g ApplePressAndHoldEnabled
defaults write com.jetbrains.intellij ApplePressAndHoldEnabled -bool true
defaults write -g KeyRepeat -int 5
```

Restart the affected apps. Running the installer again reapplies its key repeat settings.

References: [IdeaVim key-repeat setting](https://jetbrains.github.io/ideavim/2.46.2/), [IntelliJ Vim configuration](https://www.jetbrains.com/help/idea/using-product-as-the-vim-editor.html), [supported IdeaVim options](https://github.com/JetBrains/ideavim/blob/master/doc/set-commands.md), [shortcut conflict handlers](https://github.com/JetBrains/ideavim/wiki/sethandler).

## Shortcuts

The leader key is **Space**. Press the next keys within 700 ms.

| Keys | Both editors |
| --- | --- |
| `Space w` | Save the current file |
| `Space Space` or `Ctrl-L` | Clear search highlighting |
| `Y` | Yank from the cursor to the end of the line |
| `Space y` + motion, or Visual `Space y` | Copy to the system clipboard |
| `Space Y` | Copy to end of line to the system clipboard |
| `Space p` / `Space P` | Paste from the system clipboard after / before the cursor |
| Visual `<` / `>` | Change indentation and keep the selection |

| Keys | IntelliJ only |
| --- | --- |
| `Space f` / `Space b` | Find file / switch file |
| `Space /` | Find in files |
| `Space r` / `Space =` | Rename symbol / reformat code |
| `gd` / `gr` / `gi` | Declaration / usages / implementation |
| `K` | Quick documentation |
| `]d` / `[d` | Next / previous error |

IdeaVim owns `Ctrl-D/U/F/B` for scrolling, `Ctrl-R` for redo, `Ctrl-O/I` for jump history, `Ctrl-W` for window commands, and `Ctrl-L` for clearing search highlights. In Insert mode these keys retain their Vim meanings except `Ctrl-I` / Tab, which goes to the IDE for completion and indentation. macOS Cmd shortcuts retain their IDE behavior.

## Verify and restore

Run `./terminal/doctor.sh` and `./terminal/tests/install.sh`. After restarting the apps, hold `j` or `k` in Normal mode in a multiline scratch file in iTerm2 Vim and IntelliJ IdeaVim. The cursor should keep moving. In an app that uses the global preference, such as TextEdit, hold `e` to check that the accent picker appears. In each editor, also test `/`, `Y`, `Space Space` and `Space w`.

To restore the previous Vim setup, remove the managed `~/.vimrc`, `~/.ideavimrc`, and `~/.vim/shared.vim` links and move any corresponding `vimrc`, `ideavimrc`, and `vim-shared.vim` backups back from the installer backup directory. If no previous file existed, remove its managed link. Do not remove the whole `~/.vim/` directory. The macOS keyboard preferences are restored separately.
