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

The accent popup is a macOS press-and-hold feature, outside Vim's mapping settings. On the reviewed machine, global `ApplePressAndHoldEnabled` was unset, IdeaVim's saved repeat choice was disabled, and only iTerm had a press-and-hold override. `KeyRepeat` was `5` and `InitialKeyRepeat` was `120`, giving a slow start to repetition.

IdeaVim offers **Settings → Editor → Vim → Enable repeating keys in macOS on press and hold**. This changes the global macOS press-and-hold preference. The equivalent commands, with a responsive repeat speed and initial delay, are:

```bash
defaults write -g ApplePressAndHoldEnabled -bool false
defaults write com.jetbrains.intellij ApplePressAndHoldEnabled -bool false
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 20
```

The global preference replaces the accent picker with repetition throughout macOS. The IntelliJ override ensures its app preference agrees. These commands are separate from the portable installer. Record your existing values with `defaults read` before changing them. Fully quit and reopen IntelliJ and terminal applications afterwards; log out and back in if macOS keeps the old repeat timing. The IDE may also request a restart when its checkbox is changed.

If you prefer the accent popup elsewhere, leave the global press-and-hold preference unset and set `ApplePressAndHoldEnabled` to `false` only for `com.jetbrains.intellij` and your terminal (`com.apple.Terminal` or `com.googlecode.iterm2`). The repeat-speed and delay settings are global. IdeaVim's checkbox reflects the global preference, so it may appear unchecked with app-only overrides.

For the original values on the reviewed machine, rollback is:

```bash
defaults delete -g ApplePressAndHoldEnabled
defaults delete com.jetbrains.intellij ApplePressAndHoldEnabled
defaults write -g KeyRepeat -int 5
defaults write -g InitialKeyRepeat -int 120
```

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

Run `./terminal/doctor.sh` and `./terminal/tests/install.sh`. In each editor, search with `/`, test `Y`, `Space Space`, and `Space w`, then hold `j` or `k` in Normal mode in a scratch file after restarting the app. A successful configuration reload does not by itself verify physical key repeat.

To restore the previous Vim setup, remove the managed `~/.vimrc`, `~/.ideavimrc`, and `~/.vim/shared.vim` links and move any corresponding `vimrc`, `ideavimrc`, and `vim-shared.vim` backups back from the installer backup directory. If no previous file existed, remove its managed link. Do not remove the whole `~/.vim/` directory. The macOS keyboard preferences are restored separately.
