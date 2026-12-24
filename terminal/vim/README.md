# Vim and IntelliJ IdeaVim

Run `./terminal/install.sh` from the repository root. It backs up existing files and links `~/.vimrc`, `~/.ideavimrc` and `~/.vim/shared.vim`. Other files in `~/.vim/` stay in place.

Vim's [vimrc](vimrc) is the starting point for both editors. The [IdeaVim configuration](ideavimrc) starts with `source ~/.vimrc`. Both editors load the leader, mappings and editing options from [shared.vim](shared.vim). The [`has('ide')` check](https://github.com/JetBrains/ideavim#ide-specific-options) stops IdeaVim before the terminal options, filetype plugins, indentation defaults and swap and undo setup. IntelliJ retains project code style and EditorConfig indentation.

In IntelliJ, install **IdeaVim** under **Settings → Plugins** if needed and enable **Tools → Vim**. Restart the IDE after first installation or when upgrading from the old shortcuts. For later edits, open `~/.ideavimrc` in IntelliJ and use the **Reload** button in the editor to clear old mappings and load the changes. In terminal Vim, run `:source ~/.vimrc`.

Edit `shared.vim` to customize both editors. Use `~/.vimrc.local` for terminal-only adjustments and `~/.ideavimrc.local` for IDE-only adjustments. Both local files load last in their respective editors. IdeaVim 2.50 lacks `filereadable()`, so the installer creates an empty `~/.ideavimrc.local` if absent. It leaves existing files and links untouched.

## Review of the previous configuration

- The existing `~/.vimrc` was a 2021 example config, with useful search, mouse, syntax and indentation defaults. No `~/.ideavimrc` existed, so IntelliJ did not share these choices.
- `set notimeout` could leave an incomplete mapping waiting indefinitely. Mappings now time out after 700 ms; terminal escape sequences have a separate 100 ms timeout. These options do not control macOS key repeat.
- `map Y y$` was recursive and applied to more modes than necessary. `nnoremap Y y$` preserves the old Normal-mode behavior.
- Search now previews matches while typing. Relative line numbers and a five-line scroll margin help with motions such as `5j` and `3k`. The current line still shows its absolute line number.
- Terminal Vim now retains undo history across sessions and stores swap/undo files under private `~/.vim/state/` directories. Swap recovery and save confirmation remain enabled. Modelines are disabled; no automatic whitespace cleanup or save hooks modify files.
- Clipboard operations are explicit (`"+` register), so ordinary deletes and yanks retain Vim's usual register behavior. The installed macOS Vim supports the system clipboard; on another platform it requires a clipboard-enabled Vim.

## macOS: holding a key should repeat

On macOS, `./terminal/install.sh` disables the press-and-hold accent picker throughout iTerm2 and IntelliJ so held keys repeat in Vim and IdeaVim. It leaves the global press-and-hold key unset. Other apps keep their own overrides or use the macOS default, which allows the accent picker.

| Preference | Scope | Installed value |
| --- | --- | --- |
| `ApplePressAndHoldEnabled` | Global | Unset |
| `ApplePressAndHoldEnabled` | iTerm2 (`com.googlecode.iterm2`) and IntelliJ (`com.jetbrains.intellij`) | `false` |
| `KeyRepeat` | Global | `2`, or your existing faster value |
| `InitialKeyRepeat` | Global | `20`, or your existing shorter delay |

Earlier installers wrote a global `true` or `false`. A [JetBrains support discussion](https://intellij-support.jetbrains.com/hc/en-us/community/posts/360002771679-IdeaVim-OS-X-Key-Repeat-not-working) reports that an explicit global value can interfere with per-app overrides. Rerunning the installer backs up and removes that key. Leave IdeaVim's macOS key repeat checkbox alone because it changes the global setting. Repeat timings still apply system-wide. For example, the installer keeps an initial delay of `15` and reduces a delay of `120` to `20`.

**Fully quit IntelliJ and iTerm2 with Cmd-Q and reopen them.** Reloading `~/.ideavimrc` alone only refreshes Vim settings. In the middle of a multiline file, press Esc and tap `j` once. It should move down one line. If a single tap inserts text, check **Tools → Vim** and editor focus. If a tap works but holding the key stops moving or opens the accent picker, run `./terminal/doctor.sh` to check the stored preferences. A successful check cannot verify physical key repeat.

### Restore keyboard preferences

Before changing a preference, the installer records its domain, key and previous value in `macos-key-repeat.txt` in the printed backup directory under `~/.terminal-setup-backups/`. Only changed preferences appear in the file. Reinstalling with the same values leaves the original backup intact.

Restore each entry using its recorded domain and key. For an `unset` entry, use `defaults delete`. For a previous boolean of `1` or `0`, use `-bool true` or `-bool false`. Restore timings with `-int`. For example, if iTerm2 had no override, IntelliJ had `1` and the old repeat speed was `5`, run

```bash
defaults delete com.googlecode.iterm2 ApplePressAndHoldEnabled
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
| `Space gd` / `Space gr` / `Space gi` | Declaration / usages / implementation |
| `Space K` | Quick documentation |
| `Space ]d` / `Space [d` | Next / previous error |

[`sethandler a:vim`](https://github.com/JetBrains/ideavim/wiki/sethandler) gives Vim priority for conflicting editor shortcuts in all modes. For example, `Ctrl-E` scrolls in Normal mode and `gi` returns to the last insertion point. `J` and `p` use Vim's join and put behavior. To give a specific shortcut back to the IDE, add a handler to `~/.ideavimrc.local`, such as `sethandler <Tab> i:ide` for Tab in Insert mode.

## Verify and restore

Run `./terminal/doctor.sh` and `./terminal/tests/install.sh`. After restarting the apps, hold `j` or `k` in Normal mode in a multiline scratch file in iTerm2 Vim and IntelliJ IdeaVim. The cursor should keep moving. In an app that uses the global preference, such as TextEdit, hold `e` to check that the accent picker appears. In each editor, also test `/`, `Y`, `Space Space` and `Space w`.

To restore the previous Vim setup, remove the managed `~/.vimrc`, `~/.ideavimrc`, and `~/.vim/shared.vim` links and move any corresponding `vimrc`, `ideavimrc`, and `vim-shared.vim` backups back from the installer backup directory. If no previous file existed, remove its managed link. Do not remove the whole `~/.vim/` directory. The macOS keyboard preferences are restored separately.
