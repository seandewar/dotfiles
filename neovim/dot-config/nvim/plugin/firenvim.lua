if not vim.g.started_by_firenvim then
  return
end

vim.o.cmdheight = 0

vim.filetype.add {
  pattern = {
    -- Assume C++, as that's what I usually use on Leetcode.
    [".*/leetcode%.com_[^/]*"] = "cpp",
  },
}

vim.g.firenvim_config = {
  localSettings = {
    [".*"] = {
      cmdline = "neovim",
      -- Only trigger firenvim when <C-E> is pressed in the browser (or whatever
      -- the key is set to in the extension's settings).
      takeover = "never",
    },
  },
}

vim.keymap.set("n", "<Esc><Esc>", "<Cmd>call firenvim#focus_page()<CR>")
vim.keymap.set("n", "<C-Z>", "<Cmd>call firenvim#hide_frame()<CR>")
