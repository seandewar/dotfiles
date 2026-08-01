local api = vim.api
local pack = vim.pack

api.nvim_create_autocmd("PackChanged", {
  group = api.nvim_create_augroup "conf_pack",
  callback = function(args)
    require("conf.pack").pack_changed(args)
  end,
})

pack.add({
  "https://github.com/tpope/vim-dispatch",
  "https://github.com/tpope/vim-repeat",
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
}, {
  confirm = false,
})

pack.add({
  -- Web browser integration.
  "https://github.com/glacambre/firenvim",
}, {
  load = false, -- Only loaded when needed.
  confirm = false,
})

local inactive_plugins = vim
  .iter(pack.get())
  :filter(function(plugin)
    return not plugin.active
  end)
  :map(function(plugin)
    return plugin.spec.name
  end)
  :totable()

if #inactive_plugins > 0 then
  vim.notify(
    ("Inactive plugins: %s. Remove via :packdel ++all"):format(
      table.concat(inactive_plugins, ", ")
    ),
    vim.log.levels.WARN
  )
end
