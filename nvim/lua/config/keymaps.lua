-- Old .vimrc keys on top of LazyVim's defaults.
-- LazyVim's own keys: press "," and wait for the which-key popup.
local map = vim.keymap.set

-- file tree, like NERDTree
map("n", "<leader><leader>", "<cmd>Neotree toggle<cr>", { desc = "Toggle file tree" })
map("n", "<C-\\>", "<cmd>Neotree reveal<cr>", { desc = "Reveal file in tree" })

-- Ctrl-p finds files, like CtrlP
map("n", "<C-p>", function() Snacks.picker.files() end, { desc = "Find files" })

-- // clears search highlight; ,hl toggles it
map("n", "//", "<cmd>nohlsearch<cr>", { silent = true, desc = "Clear search highlight" })
map("n", "<leader>hl", "<cmd>set hlsearch! hlsearch?<cr>", { desc = "Toggle search highlight" })

-- ,tw toggles wrap (LazyVim also has ,uw)
map("n", "<leader>tw", "<cmd>set invwrap<cr><cmd>set wrap?<cr>", { desc = "Toggle wrap" })

-- ,fc jumps to the next merge-conflict marker (replaces LazyVim's "find config file")
map("n", "<leader>fc", [[/\v^[<=>]{7}( .*|$)<cr>]], { desc = "Next conflict marker" })

-- ,y / ,p copy/paste between editors via ~/.vbuf
map("v", "<leader>y", ":w! ~/.vbuf<cr>", { desc = "Copy selection to ~/.vbuf" })
map("n", "<leader>y", ":.w! ~/.vbuf<cr>", { desc = "Copy line to ~/.vbuf" })
map("n", "<leader>p", ":r ~/.vbuf<cr>", { desc = "Paste ~/.vbuf" })

-- F5 undo tree, F8 symbols outline (same keys as before)
map("n", "<F5>", "<cmd>UndotreeToggle<cr>", { desc = "Undo tree" })
map("n", "<F8>", function() Snacks.picker.lsp_symbols() end, { desc = "Symbols" })

-- ,u / ,l are LazyVim groups (UI toggles, Lazy). Case the word with gUiw / guiw.

-- :Cheat or ,ch opens NVIM.md (:Cheat! opens the plain-Vim VIM.md) in a read-only split.
-- nvim/ is symlinked from the dotfiles repo, so the cheatsheets sit one level up.
local repo = vim.fn.fnamemodify(vim.fn.resolve(vim.fn.stdpath("config")), ":h")
vim.api.nvim_create_user_command("Cheat", function(opts)
  local file = repo .. (opts.bang and "/VIM.md" or "/NVIM.md")
  if vim.fn.filereadable(file) == 0 then
    vim.notify("Cheatsheet not found: " .. file, vim.log.levels.ERROR)
    return
  end
  vim.cmd("botright vsplit " .. vim.fn.fnameescape(file))
  vim.bo.readonly = true
  vim.bo.modifiable = false
  vim.wo.spell = false
  vim.diagnostic.enable(false, { bufnr = 0 }) -- no markdownlint noise in the cheatsheet
end, { bang = true, desc = "Open the cheatsheet" })
map("n", "<leader>ch", "<cmd>Cheat<cr>", { desc = "Cheatsheet" })

-- Other AI coding agents in a terminal split on the right (Claude Code is ,ac via claudecode.nvim)
local agents = { { "<leader>ax", "codex", "Codex" }, { "<leader>ao", "opencode", "OpenCode" }, { "<leader>au", "cursor-agent", "Cursor" } }
for _, a in ipairs(agents) do
  local key, cmd, name = a[1], a[2], a[3]
  local function open()
    if vim.fn.executable(cmd) == 0 then
      vim.notify(cmd .. " not found on PATH", vim.log.levels.ERROR)
      return
    end
    Snacks.terminal.toggle(cmd, { win = { position = "right", width = 0.4 } })
  end
  vim.api.nvim_create_user_command(name, open, { desc = "Toggle " .. name })
  map("n", key, open, { desc = "Toggle " .. name })
end
