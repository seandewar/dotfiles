assert(vim.fn.has "nvim-0.13" ~= 0, "init.lua: unsupported Nvim version!")

local api = vim.api
local fn = vim.fn
local fs = vim.fs
local map = vim.keymap.set
local opt = vim.opt

-- General settings {{{1
vim.loader.enable()
require("vim._core.ui2").enable {}

vim.cmd.colorscheme "kowabunga"

opt.cinoptions:append { ":0", "g0", "N-s", "j1", "l1" }
opt.completeopt:append "menuone"
opt.diffopt:append { "algorithm:histogram", "inline:char" }
opt.exrc = true -- Nvim's exrc uses :trust, so it's safe enough to enable.
opt.fillchars:append { trunc = "…", truncrl = "…", foldinner = "│" }
opt.foldlevelstart = 99
opt.foldmethod = "indent"
opt.foldtext = ""
opt.formatoptions = "croqnlj"
opt.ignorecase = true
opt.smartcase = true
opt.jumpoptions:append "view"
opt.list = true
opt.listchars = {
  tab = "▸ ",
  trail = "·",
  nbsp = "␣",
  extends = "⟩",
  precedes = "⟨",
}
opt.mouse = "a"
opt.timeout = false
opt.pumheight = 12
opt.scrolloff = 1
opt.sidescroll = 5
opt.sessionoptions:remove { "blank", "buffers" }
opt.showbreak = "↳"
opt.smoothscroll = true
opt.softtabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.spelllang = "en_gb"
opt.spelloptions:append "camel"
opt.splitbelow = true
opt.splitright = true
opt.textwidth = 80
opt.title = true
opt.undofile = true
opt.updatetime = 250 -- LSP virttext uses CursorHold for current_line now... rip
opt.wildmode = { "list:longest", "full" }
opt.wildoptions:remove "pum"
opt.winborder = "single"

opt.rulerformat = "%!v:lua.require'conf.statusline'.rulerformat()"
opt.statusline = "%!v:lua.require'conf.statusline'.statusline()"
opt.tabline = "%!v:lua.require'conf.statusline'.tabline()"

local function set_pum_max_width()
  vim.o.pummaxwidth = math.max(math.floor(vim.o.columns * 0.4), vim.o.pumwidth)
end

api.nvim_create_autocmd("VimResized", {
  group = api.nvim_create_augroup "conf_auto_pummaxwidth",
  callback = set_pum_max_width,
})
set_pum_max_width()

-- Vim bug causes glob expansion to fail with 'wildignorecase' if a parent
-- directory lacks read perms (neovim#6787). E.g: messes up netrw on Termux.
if fn.has "termux" == 0 then
  opt.wildignorecase = true
end

-- Nvim's terminal doesn't automatically tail to the output.
-- Make sure the cursor is on the last line so it does.
do
  local group = api.nvim_create_augroup "conf_terminal_tailing"

  api.nvim_create_autocmd("TermOpen", {
    group = group,
    command = "call cursor('$', 1)",
  })
  -- NOTE: Not TermLeave; it may fire before TermClose if the job exits!
  api.nvim_create_autocmd("ModeChanged", {
    group = group,
    pattern = "t:nt",
    command = "call cursor('$', 1)",
  })
end

api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, {
  group = api.nvim_create_augroup "conf_highlight_yank_put",
  callback = function()
    vim.hl.hl_op()
  end,
})

do
  local function update_colorcolumn()
    vim.wo[0][0].colorcolumn = vim.bo.modifiable and "+1" or ""
  end
  local group = api.nvim_create_augroup "conf_active_colorcolumn"
  local cc_win = nil

  api.nvim_create_autocmd("OptionSet", {
    group = group,
    pattern = "modifiable",
    callback = function()
      if api.nvim_get_current_win() == cc_win then
        update_colorcolumn()
      end
    end,
  })
  api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
    group = group,
    callback = function()
      update_colorcolumn()
      cc_win = api.nvim_get_current_win()
    end,
  })
  api.nvim_create_autocmd({ "WinLeave", "BufLeave" }, {
    group = group,
    callback = function()
      vim.wo[0][0].colorcolumn = ""
      cc_win = nil
    end,
  })
end

-- Distributed plugin settings {{{1
vim.cmd.packadd { "cfilter", bang = true }

vim.g.clipboard = "osc52"
vim.g.c_no_curly_error = 1 -- {}s inside []s are not always invalid.
vim.g.markdown_folding = 1
vim.g.qf_disable_statusline = 1
vim.g.vimsyn_comment_strings = 0

-- TODO: remove when actually disabled by default
vim.g.loaded_netrw = 1 -- Prefer Nvim's dir plugin over netrw.

-- Commands {{{1
local function tab_edit_dir(dir)
  vim.cmd.tabedit(dir)
  vim.cmd.tcd(dir)
end

api.nvim_create_user_command("ConfigDir", function(opts)
  local myvimrc = vim.env.MYVIMRC
  if not opts.bang and myvimrc and fn.filereadable(myvimrc) ~= 0 then
    -- I typically use GNU stow to create symlinks to my config.
    -- Try to find the real directory.
    tab_edit_dir(fs.dirname(fn.resolve(myvimrc)))
  else
    tab_edit_dir(fn.stdpath "config")
  end
end, { bang = true, bar = true })

api.nvim_create_user_command("DataDir", function()
  tab_edit_dir(fn.stdpath "data")
end, { bar = true })
api.nvim_create_user_command("StateDir", function()
  tab_edit_dir(fn.stdpath "state")
end, { bar = true })
api.nvim_create_user_command("RuntimeDir", function()
  tab_edit_dir(vim.env.VIMRUNTIME)
end, { bar = true })

-- Mappings {{{1
map("n", "<Leader>F", function()
  local view = fn.winsaveview()
  vim.cmd.normal { "gqal", bang = true, mods = { keepjumps = true } }
  fn.winrestview(view)
end)

map("n", "<Leader>s", "<Cmd>setlocal spell!<CR>")
map("n", "gV", "`[v`]")
map("n", "-", "<Plug>(nvim-dir-up)")

-- Swap the behaviour of k, j, <Up>, <Down> to use display lines when wrapped.
map("n", "k", "gk")
map("n", "j", "gj")
map("n", "gk", "k")
map("n", "gj", "j")
map("n", "<Up>", "g<Up>")
map("n", "<Down>", "g<Down>")
map("n", "g<Up>", "<Up>")
map("n", "g<Down>", "<Down>")

map("i", "<Up>", function()
  return fn.pumvisible() ~= 0 and "<Up>" or "<C-O>g<Up>"
end, { expr = true })
map("i", "<Down>", function()
  return fn.pumvisible() ~= 0 and "<Down>" or "<C-O>g<Down>"
end, { expr = true })
-- Useful for mobile.
map("i", "<ScrollWheelUp>", function()
  return fn.pumvisible() ~= 0 and "<C-P>" or "<ScrollWheelUp>"
end, { expr = true })
map("i", "<ScrollWheelDown>", function()
  return fn.pumvisible() ~= 0 and "<C-N>" or "<ScrollWheelDown>"
end, { expr = true })

-- Swap visual p and P as to not mess with the " register.
map("x", "p", "P")
map("x", "P", "p")

-- Just in case K is overridden; 'keywordprg' is sometimes useful.
map("n", "gK", "K")

-- vim-scriptease-inspired mapping for :Inspect.
map("n", "zS", "<Cmd>Inspect<CR>")

-- Nvim 0.6 makes Y sensible (y$), but I'm used to the default behaviour.
pcall(vim.keymap.del, "n", "Y")

-- Disable suspend mapping for Nvim on Windows as there's no way to resume!
if fn.has "win32" ~= 0 then
  map("n", "<C-Z>", "<NOP>")
end

-- From :h edit-repeat.
do
  local last ---@type vim.event.cmdatom.data?

  api.nvim_create_autocmd("CmdAtom", {
    group = api.nvim_create_augroup "conf_edit_repeat",
    callback = function(ev)
      local is_redo_or_undo = ev.data.changed
        and (ev.data.undoseq or 0) <= (vim.b[ev.buf].maxseq or 0)
      vim.b[ev.buf].maxseq =
        math.max(vim.b[ev.buf].maxseq or 0, ev.data.undoseq or 0)

      if ev.data.changed and not is_redo_or_undo and ev.data.lhs ~= "." then
        last = ev.data
      end
    end,
  })

  -- CmdAtom is deferred; schedule the replay, in case "." follows an edit.
  map(
    "n",
    ".",
    vim.schedule_wrap(function()
      if last then
        api.nvim_feedkeys(
          last.keys or last.lhs,
          last.keys and "n" or "m",
          false
        )
      end
    end)
  )
end

-- External packages {{{1
api.nvim_create_autocmd("PackChanged", {
  group = api.nvim_create_augroup "conf_pack",
  callback = function(args)
    require("conf.pack").pack_changed(args)
  end,
})

vim.pack.add({
  "https://github.com/tpope/vim-dispatch",
  "https://github.com/tpope/vim-surround",

  -- Git integration.
  "https://github.com/tpope/vim-fugitive",
  "https://github.com/tpope/vim-rhubarb",

  -- Fuzzy finding via fzf.
  "https://github.com/ibhagwan/fzf-lua",

  -- Up-to-date filetype support for Zig.
  "https://codeberg.org/ziglang/zig.vim",

  -- Tree-sitter.
  "https://github.com/nvim-treesitter/nvim-treesitter",
  "https://github.com/nvim-treesitter/nvim-treesitter-textobjects",

  -- Web browser integration.
  "https://github.com/glacambre/firenvim",
}, { confirm = false })

local inactive_packs = vim
  .iter(vim.pack.get())
  :filter(function(pack)
    return not pack.active
  end)
  :map(function(pack)
    return pack.spec.name
  end)
  :totable()
if #inactive_packs > 0 then
  vim.notify(
    ("Inactive packages: %s. Remove via :packdel ++all"):format(
      table.concat(inactive_packs, ", ")
    ),
    vim.log.levels.WARN
  )
end

-- }}}1

-- vim: fdm=marker
