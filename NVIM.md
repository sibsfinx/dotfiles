# Neovim (LazyVim) cheatsheet

Config: [`nvim/`](nvim/). Install: `brew install neovim && make nvim` (it also installs lazygit and the tree-sitter CLI). Plain `vim` still uses the classic [`.vimrc`](.vimrc) ([VIM.md](VIM.md)).

**Open this cheatsheet from Neovim: `:Cheat` or `,ch` (Markdown renders in place). `:Cheat!` opens the Vim one. In any Markdown file, `,cp` opens a live preview in the browser.**

**Leader is `,`, as in Vim.** Press `,` and wait: which-key shows every command. `,sk` searches all keymaps by name, so you can type "claude" or "git" and see the keys.

## Where is what
Every leader group, so you know where to look:

| Prefix | Group | Examples |
|---|---|---|
| `,a` | **AI agents** | `,ac` Claude Code, `,ax` Codex, `,ao` OpenCode, `,au` Cursor, `,as` send selection to Claude |
| `,b` | Buffers | `,bd` close, `,bo` close others, `,bp` pin, `[b` `]b` prev/next |
| `,c` | Code | `,ca` action, `,cr` rename, `,cf` format, `,cs` symbols, `,cm` Mason, `,cp` Markdown preview |
| `,f` | Files | `,ff` find, `,fr` recent, `,fb` buffers, `,fn` new file, `,ft` terminal, `,fp` projects |
| `,g` | Git and GitHub | `,gg` lazygit, `,gb` blame, `,gD` branch diff, `,gp` PRs, `,gi` issues |
| `,q` | Quit and sessions | `,qs` restore session, `,ql` last session, `,qq` quit all |
| `,s` | Search | `,sg` grep, `,sr` search and replace, `,st` TODOs, `,sk` keymaps, `,sh` help, `,su` undo tree |
| `,u` | UI toggles | `,uw` wrap, `,us` spelling, `,ud` diagnostics, `,uz` zen, `,uC` colour scheme |
| `,w` | Windows (splits) | `,wd` close, `,wm` zoom, `,-` `,\|` split; `Ctrl-h/j/k/l` move |
| `,x` | Problem lists (Trouble) | `,xx` diagnostics, `,xt` TODOs |
| `,<Tab>` | Tabs | `,<Tab><Tab>` new, `,<Tab>]` next, `,<Tab>d` close |
| `,l` | Lazy | plugin manager |

## Your old keys still work
| Keys | Does |
|---|---|
| `,ch` | Open this cheatsheet (also `:Cheat`) |
| `,,` | Toggle the file tree (neo-tree: `o` open, `s` vsplit, `i` split, `a` add, `d` delete, `r` rename) |
| `Ctrl-\` | Reveal the current file in the tree |
| `Ctrl-p` | Find files |
| `Ctrl-h/j/k/l` | Move between splits |
| `//` | Clear search highlight. `,hl` toggles it |
| `,tw` | Toggle wrap |
| `,fc` | Jump to the next merge-conflict marker |
| `,y` / `,p` | Copy / paste via `~/.vbuf` |
| `F5` | Undo tree |
| `F8` | Symbols in the file (was tagbar) |
| `cs"'` `ds(` `ysiw]` | Surround (tpope keys) |
| `gcc`, `gc` + motion | Comment |
| `:Git`, `:Gdiffsplit`, `:Git blame`, `:GBrowse` | Fugitive, plus GitHub via rhubarb |
| `Ctrl-y ,` | Emmet in JSX/TSX/HTML |

Changed: `,u`/`,l` are now LazyVim menus (UI toggles, Lazy). Use `gUiw` / `guiw` to change a word's case. The system clipboard is the default register, so F1/F2 are gone. `,fef` became `,cf` (format with prettier/eslint/shfmt).

## AI (`,a`)
Claude Code has the deepest integration: it runs in a split, sees your open files and selection, and shows each change as a diff. Codex, OpenCode and the Cursor agent open as their own CLI in a terminal split on the right; press the same key again to hide or show it (the session keeps running).

| Keys | Does |
|---|---|
| `,ac` | Toggle Claude Code in a split (it sees your open files and selection) |
| `,af` | Jump to the Claude split |
| `,as` (visual) | Send the selection to Claude |
| `,ab` | Add the current buffer to the context |
| `,as` in the file tree | Add the file under the cursor |
| `,aa` / `,ad` | Accept / deny a diff Claude proposes |
| `,ar` / `,aC` | Resume a past session / continue the last one |
| `,ax` / `:Codex` | Toggle Codex (`codex`) |
| `,ao` / `:OpenCode` | Toggle OpenCode (`opencode`) |
| `,au` / `:Cursor` | Toggle the Cursor agent (`cursor-agent`) |

## Code (LSP: TS, JSON, YAML, Ansible, Docker, Markdown, Bash, TOML, Lua)
| Keys | Does |
|---|---|
| typing | Completion pops up by itself. `Enter` accepts, `Ctrl-n`/`Ctrl-p` move, `Ctrl-Space` opens it, `Ctrl-e` closes it |
| `gd` / `gr` / `gI` / `gy` | Go to definition / references / implementation / type |
| `K` | Hover docs |
| `,ca` | Code action (quick fix, organize imports) |
| `,cr` | Rename symbol |
| `,cf` | Format the file or selection (format on save is off; `,uf` turns it on) |
| `]d` `[d` | Next / previous diagnostic. `,cd` shows the line's diagnostic |
| `,xx` | All diagnostics (Trouble) |
| `,cm` | Mason (language servers and tools) |
| `]f` `[f`, `]c` `[c` | Next / previous function, class |
| `af` `if`, `ac` `ic` | Select around / inside a function, class (e.g. `daf`, `vic`) |

## Find, search and move
| Keys | Does |
|---|---|
| `,ff` / `Ctrl-p` | Files |
| `,/` or `,sg` | Grep the project. `,sw` greps the word under the cursor |
| `,sr` | Search and replace across the project (grug-far) |
| `,fr` | Recent files |
| `,fb` | Open buffers |
| `,st` / `]t` `[t` | TODO/FIXME comments: list / next / previous |
| `s` + 2 letters | Jump anywhere on screen (flash). `S` selects a code block |
| `,sk` / `,sh` | Keymaps / help |

## Git and GitHub
| Keys | Does |
|---|---|
| `,gg` | Lazygit |
| `,gs` | Git status picker |
| `,gl` / `,gf` | Git log / current file's log |
| `,gb` | Blame the line |
| `]h` `[h`, `,ghs` `,ghr` | Next / previous hunk, stage / reset hunk |
| `,gD` | Diff the branch against `origin/main` (diffview) |
| `,gH` | Current file's history (diffview) |
| `,gB` / `,gY` | Open the file on GitHub / copy its GitHub link |
| `,gp` / `,gP` | List / search PRs (Octo: review, comment and approve in the editor; uses `gh` auth) |
| `,gi` / `,gI` | List / search issues |

## Splits, buffers, tabs and terminals
| Keys | Does |
|---|---|
| `Ctrl-h/j/k/l` | Move between splits, **also from inside a terminal split** (Claude, Codex, OpenCode, Cursor, `Ctrl-/` shell) |
| `Esc Esc` | In a terminal split: normal mode to scroll and copy. `i` goes back to typing |
| `,ac` `,ax` `,ao` `,au`, `Ctrl-/` | Show / hide that agent or the shell terminal; it keeps running while hidden |
| `,-` / `,\|` | Split below / right |
| `,wd` | Close the split. `,wm` (or `,uZ`) zooms it to full screen and back |
| `Ctrl-Up/Down/Left/Right` | Resize the split |
| `Shift-h` / `Shift-l` (or `[b` `]b`) | Previous / next buffer (the tabs along the top) |
| `,bd` / `,bo` | Close this buffer / all the others. `,bp` pins one |
| `` ,` `` or `Ctrl-^` | Jump back to the previous file |
| `,fb` | Pick an open buffer by name |
| `,<Tab><Tab>`, `,<Tab>]` `,<Tab>[`, `,<Tab>d` | New tab, next / previous tab, close tab |
| `Ctrl-o` / `Ctrl-i` | Jump back / forward through places you've been |
| `,qs` / `,ql` | Bring back the files you had open last time (in this folder / anywhere) |

## When you're stuck
| Situation | Do |
|---|---|
| Something odd at the bottom, you don't know which mode you're in | `Esc` (twice is fine) |
| A small window full of your old `:` commands opened | You hit `q:` by accident. `Ctrl-c` then `Esc`, or `:q` |
| The status line shows `recording @x` | You hit `q` + a letter. Press `q` again to stop |
| Stuck in a terminal split | `Ctrl-h` to leave it, or `,ac` / `,ax`… / `Ctrl-/` to hide it |
| A pop-up or picker won't go away | `Esc`. `,un` dismisses notifications |
| You want out without saving anything | `,qq` asks about unsaved files. `:qa!` throws them away |
| Undid too much | `Ctrl-r` redoes, `F5` shows the whole undo tree |
| Forgot a key | `,ch` (this sheet), press `,` and wait, `,sk` to search keys, `,?` for keys in this buffer, `,sh` for help |
| Something is broken after an update | `,l` shows plugin errors. `:checkhealth` checks the setup. `make test-nvim` runs the config tests |

## Plugins: what each one does
| Plugin | Does | Keys / commands |
|---|---|---|
| **LazyVim** | The base distribution: sensible options, keymaps and the plugins below | `,l` |
| lazy.nvim | Plugin manager; versions pinned in `nvim/lazy-lock.json` | `,l`, `:Lazy` |
| **claudecode.nvim** | Claude Code inside nvim | `,ac`, `,as`, `,aa`… |
| (config) | Codex, OpenCode, Cursor agent in a terminal split (snacks terminal) | `,ax`, `,ao`, `,au` |
| snacks.nvim | File and grep pickers, terminal, notifications, zen mode, dashboard | `,f…`, `,s…`, `Ctrl-/`, `,uz` |
| neo-tree.nvim | File tree | `,,`, `Ctrl-\`, `,e` |
| which-key.nvim | Pop-up list of keys after `,` | press `,` and wait |
| flash.nvim | Jump to any visible spot with 2 letters | `s`, `S` |
| grug-far.nvim | Project-wide search and replace | `,sr` |
| todo-comments.nvim | Highlights and lists TODO/FIXME/HACK | `,st`, `]t` |
| trouble.nvim | Lists of diagnostics, references, TODOs | `,x…`, `,cs` |
| persistence.nvim | Restores the files you had open | `,qs`, `,ql` |
| bufferline.nvim | Buffer tabs along the top | `[b` `]b`, `,b…` |
| lualine.nvim | Status line | |
| noice.nvim | Nicer command line and messages | `,sn…` |
| mini.ai | Extra text objects (`af` function, `ac` class, `aa` argument) | `vaf`, `dia`… |
| mini.pairs | Closes brackets and quotes as you type | `,up` toggles |
| mini.icons | File icons | |
| nvim-lspconfig + mason.nvim + mason-lspconfig | Language servers and tools, installed by Mason | `,cm`, `gd`, `K`… |
| blink.cmp + friendly-snippets | Completion menu and snippets | `Enter`, `Ctrl-Space` |
| conform.nvim | Formatting (prettier, shfmt, stylua) | `,cf` |
| nvim-lint | Linting (eslint, markdownlint, hadolint, ansible-lint, shellcheck) | `,ud` hides |
| nvim-treesitter (+ textobjects, ts-autotag, ts-comments) | Syntax highlighting, code text objects, auto-closing HTML/JSX tags, comment style per language | `]f`, `af`… |
| lazydev.nvim | Completion for nvim's own Lua API when editing the config | |
| SchemaStore.nvim | JSON/YAML schemas (package.json, GitHub Actions, docker-compose…) | |
| nvim-ansible | Detects Ansible YAML | |
| render-markdown.nvim | Renders Markdown in the buffer | `,um` toggles |
| markdown-preview.nvim | Live Markdown preview in the browser | `,cp` |
| gitsigns.nvim | Changed lines in the gutter, hunks, line blame | `]h`, `,gh…`, `,gb` |
| vim-fugitive + vim-rhubarb | `:Git` commands, GitHub links | `:Git`, `:GBrowse` |
| diffview.nvim | Branch diffs and file history | `,gD`, `,gH` |
| octo.nvim | GitHub PRs and issues in nvim | `,gp`, `,gi` |
| vim-surround + vim-repeat | tpope surround keys | `cs` `ds` `ys` |
| undotree | Undo history tree | `F5`, `,su` |
| emmet-vim | HTML/JSX abbreviations | `Ctrl-y ,` |
| jellybeans.vim | Colour scheme (tokyonight and catppuccin are installed too) | `,uC` |

## Other
- `,ft` opens a terminal, and `Ctrl-/` toggles it.
- `,uw` toggles wrap, `,us` spelling, `,ul` line numbers, `,uh` inlay hints.
- `,qq` quits all.
- Trailing whitespace is stripped on save, except in Markdown.
- Temp files skip undo history, so `sops`/`git commit` content never lands in the undo dir.
- After `U` (update) in `,l`, commit `nvim/lazy-lock.json`.

## Tests
`make test-nvim` (or `make test` for both editors) starts the editor against this config in a throwaway home under `tests/.home`, checks that plugins load, the keys above, `:Cheat`, LSP completion and go-to-definition, tree-sitter and save behaviour, and prints ok/FAIL per check. Add a check to `tests/nvim/test.lua` when you add a key or plugin.
