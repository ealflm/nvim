-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

local utils = require("config.utils")

vim.api.nvim_create_autocmd("BufReadPost", {
  callback = function()
    local root = utils.get_project_root()
    if root:match("^/home/ealflm/dev/kidsplaza%-mobile%-ecommerce") then
      utils.set_indent(4)
    end
  end,
})
