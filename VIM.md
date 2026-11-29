# Vim cheatsheet

Config: [`.vimrc`](.vimrc). Install: `make vim`. Plugins: vim-plug (`:PlugInstall`, `:PlugUpdate`, `:PlugClean`, `:PlugStatus`).

**Open this cheatsheet from Vim: `:Cheat` or `,ch` (rendered; `j`/`k` scroll, `q` closes). `:Cheat!` opens the raw Markdown.**

**Leader is `,`.** `\` is not mapped as leader. `Ctrl-\` reveals the current file in NERDTree.

## Leader keys
| Keys | Does |
|---|---|
| `,ch` | Open this cheatsheet (also `:Cheat`) |
| `,ac` `,ax` `,ao` `,au` | **AI:** open Claude Code / Codex / OpenCode / Cursor agent in a split (also `:Claude`, `:Codex`, `:OpenCode`, `:Cursor`). `,as` on a selection copies it for Claude |
| `,,` | Toggle NERDTree (file tree) |
| `,fef` | Re-indent the whole file |
| `,tw` | Toggle line wrap |
| `,fc` | Jump to the next merge-conflict marker |
| `,u` / `,l` | UPPER / lower-case the word under the cursor |
| `,y` / `,p` | Copy the line or selection to `~/.vbuf` / paste it (works across Vim instances) |
| `,hl` | Toggle search highlighting |
| `,e` | Expand an emmet abbreviation (`ul>li.item*3` → markup) in html/jsx/tsx/vue/svelte. In insert mode: `Ctrl-y ,` |
| `,b` `,B` | Buffergator: open the buffer list / close it |
| `,to` `,tc` | Buffergator tab list: open / close |

## Other keys
| Keys | Does |
|---|---|
| `Ctrl-h/j/k/l` | Move between splits |
| `Ctrl-\` | Reveal the current file in NERDTree |
| `Ctrl-p` | CtrlP fuzzy file finder (`Ctrl-f`/`Ctrl-b` switch mode: files/buffers/MRU) |
| `//` | Clear search highlight |
| `F1` / `F2` | Paste from / copy to the macOS clipboard |
| `F4` | Toggle paste mode |
| `F5` | Undotree (undo history is kept across sessions in `~/.vim/undo`) |
| `F8` | Tagbar (outline; needs Universal Ctags, which `make vim` installs) |
| `:w!!` | Save with sudo |

## Splits, buffers, tabs and terminals
| Keys | Does |
|---|---|
| `Ctrl-h/j/k/l` | Move between splits (from a file window) |
| `Ctrl-w h/j/k/l` | Move between splits, **also from inside a terminal split** (Claude, Codex…), where plain `Ctrl-h` is backspace |
| `Ctrl-w N` | In a terminal split: switch to normal mode to scroll and copy its output. `i` goes back to typing |
| `Ctrl-w :` | In a terminal split: run a Vim command without leaving it |
| `:vsp file` / `:sp file` | Open a file in a split on the right / below |
| `Ctrl-w c` or `:q` | Close the current split. `Ctrl-w o` closes all the others |
| `Ctrl-w =` | Make all splits the same size. `Ctrl-w _` / `Ctrl-w \|` maximise height / width |
| `Ctrl-w <` `>` `+` `-` | Resize the split (put a count first, e.g. `10 Ctrl-w >`) |
| `Ctrl-^` | Jump back to the previous file |
| `:ls`, `:b name`, `,b` | List buffers, switch by (part of a) name, buffer list window |
| `[b` `]b` | Previous / next buffer |
| `gt` `gT`, `:tabnew` | Next / previous tab, new tab |
| `Ctrl-o` / `Ctrl-i` | Jump back / forward through places you've been (works across files) |
| `:copen` `:cclose`, `[q` `]q` | Quickfix list (`:Ack` results, `:make` errors): open / close / previous / next |

## When you're stuck
| Situation | Do |
|---|---|
| Something odd at the bottom, you don't know which mode you're in | `Esc` (twice is fine) |
| A small window full of your old `:` commands opened | You hit `q:` by accident. `Ctrl-c` then `Esc`, or `:q` |
| The status line says `recording @x` | You hit `q` + a letter. Press `q` again to stop |
| Stuck in a terminal split | `Ctrl-w h` to leave it, or `Ctrl-w :q!` to close it |
| You want out without saving anything | `:qa!` |
| "E37: No write since last change" | `:w` to save first, or add `!` (`:q!`) to throw the changes away |
| Undid too much | `Ctrl-r` redoes, `F5` shows the whole undo tree |
| Forgot a key | `,ch` (this sheet), `:help topic`, `:map ,` lists your leader keys |

## Plugins: what each one does
| Plugin | Does | Keys / commands |
|---|---|---|
| **AI agents** | Open `claude`, `codex`, `opencode` or `cursor-agent` in a terminal split on the right; the same key jumps back to it. `,as` on a selection copies it with its file and line numbers, so you can paste it into Claude. nvim has the deeper integration (diffs, sends files) | `,ac` `,ax` `,ao` `,au`, `,as` (visual) |
| vim-plug | Plugin manager | `:PlugInstall`, `:PlugUpdate`, `:PlugClean` |
| NERDTree | File tree | `,,`, `Ctrl-\` |
| CtrlP | Fuzzy finder for files, buffers, recent files | `Ctrl-p`, then `Ctrl-f`/`Ctrl-b` to switch mode |
| ack.vim | Project search with rg | `:Ack pattern`, then `]q` `[q` |
| buffergator | Buffer list | `,b` / `,B` |
| tagbar | Outline of functions and classes (Universal Ctags) | `F8` |
| undotree | Undo history tree | `F5` |
| fugitive | Git: `:Git` status (`s`/`u` stage/unstage, `cc` commit, `=` diff) | `:Git`, `:Git blame`, `:Gdiffsplit`, `:Git push` |
| surround | Change, delete or add quotes and brackets | `cs"'`, `ds(`, `ysiw]` |
| commentary | Comment lines | `gcc`, `gc` + motion |
| repeat | Makes `.` repeat surround and commentary | `.` |
| unimpaired | Bracket pairs | `[b` `]b` buffers, `[q` `]q` quickfix, `[<Space>` blank line |
| endwise | Adds `end` after `def`, `if`, `do` | |
| tabular | Align text | `:Tab /=` |
| supertab | Tab completion: the language's keywords (`fun` → `func`/`function`), then words from open buffers | `Tab`, again to cycle |
| emmet-vim | HTML/JSX abbreviations | `,e`, or `Ctrl-y ,` in insert mode |
| editorconfig | Follows `.editorconfig` | |
| sleuth | Detects indent style per file | |
| sensible | Sensible defaults | |
| projectionist + rails | Jump between related files | `:A`, `:R`, `:Emodel user` |
| dispatch | Run builds and tests in the background | `:Make`, `:Dispatch rspec` |
| bundler | Bundler commands | `:Bundle` |
| airline | Status line (mode, branch, `[N]trailing`) | |
| jellybeans | Colour scheme | |
| vim-polyglot | Syntax and indent for about 100 languages, including TS/TSX, MDX, YAML and TOML | |

Formats: TS/JS/JSON/YAML/Markdown/HTML/CSS use 2-space indent. Markdown and MDX get soft wrap and spell check, and frontmatter is highlighted (SKILL.md, docs).

## Defaults worth knowing
- Line numbers and cursorline are on. Wrap is off.
- 4-space tabs, unless sleuth or editorconfig detect something else.
- Search is case-insensitive unless you type a capital letter.
- Trailing whitespace is stripped on every save.
- No swap or backup files. Persistent undo is on, except for temp files (`/tmp`, `$TMPDIR`). That way `sops file.yaml` and `git commit` never leave decrypted text in `~/.vim/undo`.
- The mouse is on, and the system clipboard is used when Vim is built with `+clipboard`.

## Workflows
- **Find and open:** `Ctrl-p`, then type part of the path. Or `,,` to browse, then `o` to open, `s` for a vertical split, `i` for a horizontal split.
- **Search the project:** `:Ack foo`, then `]q`/`[q` through results. `:cclose` closes the list.
- **Commit:** `:Git`, stage with `s`, `cc`, write the message, `:wq`. Then `:Git push`.
- **Rails hop:** `:A` jumps between a model and its spec. `:Econtroller users` opens a controller.
- **Resolve a conflict:** `,fc` jumps to the next marker, `:Gdiffsplit!` opens a 3-way diff.
- **Undo something from yesterday:** `F5`, then pick a state in the tree.
- **Personal overrides:** put them in `~/.vimrc.after`, which isn't tracked.

## Tests
`make test-vim` (or `make test` for both editors) starts the editor against this config in a throwaway home under `tests/.home`, checks that plugins load, the keys above, `:Cheat`, Tagbar, Tab completion and save behaviour, and prints ok/FAIL per check. Add a check to `tests/vim/test.vim` when you add a key or plugin.
