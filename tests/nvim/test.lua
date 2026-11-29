-- Tests for the LazyVim config in nvim/. Run with `make test-nvim` (tests/run.sh nvim).
-- Each check writes "ok" or "FAIL" to $TEST_RESULTS; run.sh prints them and fails on FAIL.

local results = {}
local tests_dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
local fixtures = tests_dir .. "/fixtures"

local function check(name, ok, detail)
  table.insert(results, (ok and "ok    " or "FAIL  ") .. name .. ((ok or not detail) and "" or ("   (" .. tostring(detail) .. ")")))
end

local function feed(keys)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), "x", false)
end

local function win_filetypes()
  local fts = {}
  for _, w in ipairs(vim.api.nvim_list_wins()) do
    table.insert(fts, vim.bo[vim.api.nvim_win_get_buf(w)].filetype)
  end
  return fts
end

local function has_ft(ft) return vim.tbl_contains(win_filetypes(), ft) end

local function reset()
  -- a fresh tab with an empty buffer, so side panels (neo-tree, pickers) from the last test are gone
  pcall(vim.cmd, "silent! tabnew")
  pcall(vim.cmd, "silent! tabonly!")
  pcall(vim.cmd, "silent! only!")
  local cur = vim.api.nvim_get_current_buf()
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if b ~= cur then pcall(vim.api.nvim_buf_delete, b, { force = true }) end
  end
end

local function run(name, fn)
  local ok, err = pcall(fn)
  if not ok then check(name, false, err) end
  reset()
end

local tests = {}

function tests.startup()
  local errors = {}
  for _, l in ipairs(vim.split(vim.fn.execute("messages"), "\n")) do
    -- E1568 only means the test pseudo-terminal didn't answer a colour query
    if (l:match("^E%d+") or l:match("Error")) and not l:match("^E1568") then table.insert(errors, l) end
  end
  check("starts without errors", #errors == 0, table.concat(errors, " | "))
  check('leader is ","', vim.g.mapleader == ",")
  check("jellybeans colours", vim.g.colors_name == "jellybeans", vim.g.colors_name)
  local lazy = require("lazy").stats()
  check(lazy.count .. " plugins known to lazy.nvim, none missing", #vim.tbl_filter(function(p)
    return not p._.installed
  end, require("lazy.core.config").plugins) == 0)
end

function tests.mappings()
  local expect = {
    [",,"] = "Neotree toggle", ["<C-\\>"] = "Neotree reveal", ["<C-P>"] = "Find files",
    ["<C-H>"] = "Left Window", ["<C-J>"] = "Lower Window", ["<C-K>"] = "Upper Window", ["<C-L>"] = "Right Window",
    ["//"] = "nohlsearch", [",hl"] = "hlsearch", [",tw"] = "invwrap", [",fc"] = "[<=>]{7}",
    [",y"] = ".vbuf", [",p"] = ".vbuf", ["<F5>"] = "UndotreeToggle", ["<F8>"] = "Symbols",
    [",ch"] = "Cheat", [",gg"] = "Lazygit", [",cf"] = "Format", [",ff"] = "Find Files", [",/"] = "Grep",
    [",l"] = "Lazy", [",ac"] = "Claude", ["<S-H>"] = "Prev Buffer", ["<S-L>"] = "Next Buffer", [",-"] = "Split Window Below",
    [",|"] = "Split Window Right", [",wd"] = "Delete Window", [",ax"] = "Codex", [",ao"] = "OpenCode", [",au"] = "Cursor", [",sr"] = "Search and Replace", [",st"] = "Todo",
  }
  for lhs, want in pairs(expect) do
    local m = vim.fn.maparg(lhs, "n", false, true)
    local text = (m.rhs or "") .. " " .. (m.desc or "")
    check("normal map " .. lhs, text:find(want, 1, true) ~= nil, 'got "' .. text .. '"')
  end
  check("tpope surround (ys)", vim.fn.maparg("ys", "n") ~= "")
  for _, cmd in ipairs({ "Neotree", "UndotreeToggle", "Git", "GBrowse", "DiffviewOpen", "Mason", "Octo", "Cheat", "Codex", "OpenCode", "Cursor" }) do
    check(":" .. cmd .. " exists", vim.fn.exists(":" .. cmd) == 2)
  end
end

function tests.tools()
  check("lazygit installed (,gg)", vim.fn.executable("lazygit") == 1)
  check("tree-sitter CLI installed", vim.fn.executable("tree-sitter") == 1)
  local mkdp = vim.fn.stdpath("data") .. "/lazy/markdown-preview.nvim/app/bin/markdown-preview-macos-arm64"
  check("markdown-preview binary complete (,cp)", vim.fn.getfsize(mkdp) > 40 * 1024 * 1024, vim.fn.getfsize(mkdp))
end

function tests.windows()
  vim.cmd.edit(fixtures .. "/sample.ts")
  vim.cmd("Neotree toggle")
  vim.wait(3000, function() return has_ft("neo-tree") end)
  check(",, (Neotree toggle) opens the file tree", has_ft("neo-tree"), table.concat(win_filetypes(), ","))
  vim.cmd("Neotree close")
  vim.wait(3000, function() return not has_ft("neo-tree") end)
  check("the file tree closes again", not has_ft("neo-tree"), table.concat(win_filetypes(), ","))
  reset()
  vim.cmd.edit(fixtures .. "/sample.ts")
  vim.fn.maparg("<C-p>", "n", false, true).callback()
  vim.wait(5000, function() return #Snacks.picker.get() > 0 end)
  local pickers = Snacks.picker.get()
  check("Ctrl-p opens the file picker", #pickers > 0 and pickers[1].opts.source == "files",
    #pickers > 0 and pickers[1].opts.source or "no picker")
  for _, p in ipairs(pickers) do p:close() end
  vim.wait(500)
  reset()
  vim.cmd.edit(fixtures .. "/sample.ts")
  vim.cmd("vsplit")
  vim.cmd("wincmd h") -- LazyVim opens splits on the right; start from the left one
  local start = vim.fn.winnr()
  feed("<C-l>")
  local right = vim.fn.winnr()
  feed("<C-h>")
  check("Ctrl-l / Ctrl-h move between splits", right ~= start and vim.fn.winnr() == start,
    "wins " .. table.concat(win_filetypes(), ",") .. " start " .. start .. " right " .. right .. " now " .. vim.fn.winnr())
end

function tests.agents()
  for _, a in ipairs({ { ",ax", "codex" }, { ",ao", "opencode" }, { ",au", "cursor-agent" } }) do
    if vim.fn.executable(a[2]) == 0 then
      check(a[2] .. " on PATH (skipping " .. a[1] .. ")", false)
    else
      vim.fn.maparg(a[1], "n", false, true).callback()
      vim.wait(3000, function() return has_ft("snacks_terminal") end)
      local job
      for _, w in ipairs(vim.api.nvim_list_wins()) do
        local b = vim.api.nvim_win_get_buf(w)
        if vim.bo[b].filetype == "snacks_terminal" then job = vim.b[b].terminal_job_id end
      end
      check(a[1] .. " opens " .. a[2] .. " in a terminal split", job ~= nil, table.concat(win_filetypes(), ","))
      local nav = {}
      for _, mp in ipairs(vim.api.nvim_buf_get_keymap(0, "t")) do nav[mp.lhs] = mp.desc end
      check("Ctrl-h/j/k/l move out of the " .. a[2] .. " terminal", (nav["<C-H>"] or ""):find("Left") and (nav["<C-L>"] or ""):find("Right"),
        vim.inspect(nav))
      if job then vim.fn.jobstop(job) end
      vim.wait(500)
      reset()
    end
  end
end

function tests.cheat()
  feed(",ch")
  check(",ch opens NVIM.md", vim.fn.expand("%:t") == "NVIM.md", vim.fn.expand("%:t"))
  check("cheatsheet is read-only", vim.bo.readonly and not vim.bo.modifiable)
  check("no markdownlint noise in the cheatsheet", not vim.diagnostic.is_enabled({ bufnr = 0 }))
  check("cheatsheet Markdown is rendered (render-markdown)", package.loaded["render-markdown"] ~= nil)
  vim.cmd("only!")
  vim.cmd("Cheat!")
  check(":Cheat! opens VIM.md", vim.fn.expand("%:t") == "VIM.md", vim.fn.expand("%:t"))
end

function tests.typescript()
  vim.cmd.edit(fixtures .. "/sample.ts")
  local ok_ts = pcall(vim.treesitter.get_parser, 0, "typescript")
  check("tree-sitter TypeScript parser", ok_ts)
  -- the first run waits for Mason to install vtsls, then reopens the file so it attaches
  local vtsls = vim.fn.stdpath("data") .. "/mason/bin/vtsls"
  if vim.fn.executable(vtsls) == 0 then
    vim.wait(600000, function() return vim.fn.executable(vtsls) == 1 end, 1000)
    vim.wait(5000)
    vim.cmd("edit!")
  end
  check("Mason installed vtsls", vim.fn.executable(vtsls) == 1)
  local client
  vim.wait(60000, function()
    client = vim.lsp.get_clients({ bufnr = 0, name = "vtsls" })[1]
    return client ~= nil and client.initialized
  end, 500)
  check("TypeScript language server (vtsls) attaches", client ~= nil)
  if not client then return end
  vim.wait(3000)
  for lhs, want in pairs({ [",ca"] = "Code Action", [",cr"] = "Rename", ["gd"] = "Definition", ["K"] = "Hover" }) do
    local m = vim.fn.maparg(lhs, "n", false, true)
    check("LSP map " .. lhs, (m.desc or ""):find(want, 1, true) ~= nil, m.desc)
  end
  -- completion for `export fun` on a new last line offers `function`
  local buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(buf, -1, -1, false, { "export fun" })
  local line = vim.api.nvim_buf_line_count(buf) - 1
  local labels = {}
  vim.wait(15000, function()
    local res = vim.lsp.buf_request_sync(buf, "textDocument/completion", {
      textDocument = vim.lsp.util.make_text_document_params(buf),
      position = { line = line, character = 10 },
    }, 5000) or {}
    for _, r in pairs(res) do
      local items = r.result and (r.result.items or r.result) or {}
      for _, it in ipairs(items) do labels[it.label] = true end
    end
    return labels["function"] ~= nil
  end, 1000)
  check('LSP completes "export fun" -> function', labels["function"] ~= nil, vim.tbl_count(labels) .. " items")
  -- go to definition: hello() is defined on line 1
  vim.api.nvim_buf_set_lines(buf, -1, -1, false, { "hello('x')" })
  local def = vim.lsp.buf_request_sync(buf, "textDocument/definition", {
    textDocument = vim.lsp.util.make_text_document_params(buf),
    position = { line = vim.api.nvim_buf_line_count(buf) - 1, character = 1 },
  }, 5000) or {}
  local def_line
  for _, r in pairs(def) do
    local loc = r.result and (r.result[1] or r.result)
    if loc then def_line = (loc.range or loc.targetSelectionRange or loc.targetRange).start.line end
  end
  check("gd finds hello() on line 1", def_line == 0, def_line)
  vim.cmd("bwipeout!")
end

function tests.saving()
  local dir = vim.fn.tempname()
  vim.fn.mkdir(dir, "p")
  vim.cmd.edit(dir .. "/a.txt")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "trailing   ", "ok" })
  vim.cmd("silent write")
  check("trailing whitespace stripped on save", vim.fn.readfile(dir .. "/a.txt")[1] == "trailing")
  check("no undo file for temp files (sops, git commit)", not vim.bo.undofile)
  vim.cmd("bwipeout!")
  vim.cmd.edit(dir .. "/a.md")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "line break  ", "next" })
  vim.cmd("silent write")
  check("Markdown keeps trailing spaces (line breaks)", vim.fn.readfile(dir .. "/a.md")[1] == "line break  ")
  vim.cmd("bwipeout!")
  vim.fn.delete(dir, "rf")
  check("persistent undo on for normal files", vim.o.undofile)
end

local started = false
local function main()
  if started then return end
  started = true
  vim.defer_fn(function()
    for _, name in ipairs({ "startup", "mappings", "tools", "typescript", "windows", "agents", "cheat", "saving" }) do
      run(name, tests[name])
    end
    vim.fn.writefile(results, vim.env.TEST_RESULTS)
    vim.cmd("qa!")
  end, 3000)
end

-- LazyVim loads keymaps and most plugins on VeryLazy, after the UI is up
vim.api.nvim_create_autocmd("User", { pattern = "VeryLazy", once = true, callback = main })
vim.defer_fn(main, 15000) -- in case VeryLazy already fired before this file was loaded
