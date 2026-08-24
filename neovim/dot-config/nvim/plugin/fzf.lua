local map = vim.keymap.set

local fzf = require "fzf-lua"

fzf.setup {
  -- We need to make sure the --bind happens after --history, so we can't use
  -- the fzf_opts or fzf keys to map Up/Down or override CTRL-N/P.
  fzf_args = ("--history=" .. vim.fn.stdpath "data" .. "/fzf_history")
    .. " --bind=ctrl-n:down,ctrl-p:up"
    .. " --bind=down:next-history,up:previous-history",
  fzf_opts = { ["--cycle"] = "" },

  winopts = {
    backdrop = 100,
    preview = {
      wrap = true,
      winopts = { number = false },
    },
  },

  defaults = {
    file_icons = false,
    follow = true,
  },

  buffers = {
    previewer = "builtin",
  },
  blines = {
    previewer = "builtin",
  },
  diagnostics = {
    diag_source = true,
  },
  lsp = {
    symbols = { symbol_style = 3 },
  },

  previewers = {
    builtin = {
      -- Regex highlighting is faster for the initial parse, which makes it
      -- better suited than tree-sitter for the previewer, though less accurate.
      treesitter = { enabled = false },
    },
    cat = { args = "" }, -- Disable the default-enabled line numbers.
  },

  fzf_colors = true,
}
fzf.register_ui_select()

map("n", "<Leader>f/", "<Cmd>FzfLua blines<CR>")
map("n", "<Leader>fG", "<Cmd>FzfLua grep_cword<CR>")
map("n", "<Leader>fb", "<Cmd>FzfLua buffers<CR>")
map("n", "<Leader>ff", "<Cmd>FzfLua files<CR>")
map("n", "<Leader>fg", "<Cmd>FzfLua live_grep<CR>")
map("n", "<Leader>fj", "<Cmd>FzfLua jumps<CR>")
map("n", "<Leader>fc", "<Cmd>FzfLua changes<CR>")
-- ":browse oldfiles" uses vim.ui.select() since 0.13, but ":FzfLua oldfiles"
-- is better as it shows a file preview.
map("n", "<Leader>fo", "<Cmd>FzfLua oldfiles<CR>")
map("n", "<Leader>fr", "<Cmd>FzfLua resume<CR>")
map("n", "<Leader>ft", "<Cmd>FzfLua tags<CR>")
map("n", "<Leader>fT", "<Cmd>FzfLua tagstack<CR>")
map("n", "<Leader>fu", "<Cmd>FzfLua undotree<CR>")

map("n", "<Leader>gf", "<Cmd>FzfLua git_files<CR>")
