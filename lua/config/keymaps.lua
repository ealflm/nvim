-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

vim.api.nvim_create_user_command("F", function()
  vim.cmd("noautocmd w")
end, {})

-- Toggle git add/reset for the current file with <leader>;
vim.api.nvim_set_keymap("n", "<leader>;", [[:lua GitToggle()<CR>]], { noremap = true, silent = true })

-- Lua function to toggle git add/reset
function GitToggle()
  local file = vim.fn.expand("%:p") -- Get the absolute path of the current file
  local repo_path = vim.fn.getcwd() -- Get the current working directory (assumed to be the root of your repo)
  local relative_file = file:sub(#repo_path + 2) -- Get the relative file path

  local handle = io.popen("git diff --name-only --cached") -- Run `git diff --name-only --cached` to check staged files
  local result = handle:read("*a") -- Get the output of the command
  handle:close()

  if result:find(relative_file, 1, true) then
    -- If the file is staged, unstage it
    vim.cmd("!git reset HEAD " .. relative_file)
  else
    -- If the file is not staged, stage it
    vim.cmd("!git add " .. relative_file)
  end
end

local hyper_git = require("config.hyper-git")

vim.keymap.set("n", "<C-n>", hyper_git.next_git_file, { desc = "Next Git changed file" })
vim.keymap.set("n", "<C-p>", hyper_git.prev_git_file, { desc = "Previous Git changed file" })
vim.keymap.set("n", "<C-m>", hyper_git.first_git_file, { desc = "First Git changed file" })

vim.keymap.set("n", "<C-'>", function()
  if vim.wo.diff then
    local bufname = vim.api.nvim_buf_get_name(0)
    if bufname:match("gitsigns") then
      vim.cmd("q")
    else
      vim.cmd("wincmd p | q")
    end
  else
    require("gitsigns").diffthis()
  end
end, { desc = "Toggle Git diffthis" })
