-- utils.lua
local M = {}

function M.get_project_root()
  return vim.fn.getcwd()
end

function M.set_indent(width)
  vim.opt_local.shiftwidth = width
  vim.opt_local.tabstop = width
  vim.opt_local.softtabstop = width
  vim.opt_local.expandtab = true
end

return M
