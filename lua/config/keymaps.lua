-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

vim.api.nvim_create_user_command("F", function()
  vim.cmd("noautocmd w")
end, {})

-- Toggle git stage/unstage for the current file with <leader>;
vim.api.nvim_set_keymap("n", "<leader>;", [[:lua GitToggle()<CR>]], { noremap = true, silent = true })

function GitToggle()
  local file = vim.fn.expand("%:p")
  local repo_path = vim.fn.system("git rev-parse --show-toplevel"):gsub("%s+$", "")
  if vim.v.shell_error ~= 0 then
    vim.notify("Not in a git repository", vim.log.levels.ERROR)
    return
  end
  local relative_file = file:sub(#repo_path + 2)

  local staged = vim.fn.system("git diff --name-only --cached -- " .. vim.fn.shellescape(relative_file))
  if staged ~= "" then
    vim.cmd("!git reset HEAD " .. vim.fn.shellescape(relative_file))
  else
    vim.cmd("!git add " .. vim.fn.shellescape(relative_file))
  end

  pcall(function()
    require("neo-tree.sources.manager").refresh("filesystem")
    require("neo-tree.sources.manager").refresh("git_status")
  end)
end

local hyper_git = require("config.hyper-git")

vim.keymap.set("n", "<C-n>", hyper_git.next_git_file, { desc = "Next Git changed file" })
vim.keymap.set("n", "<C-p>", hyper_git.prev_git_file, { desc = "Previous Git changed file" })
vim.keymap.set("n", "<C-m>", hyper_git.first_git_file, { desc = "First Git changed file" })

-- Copy Claude Code file ref: "@path" in normal mode, "@path#Lstart-Lend" in visual mode
local function copy_claude_ref(visual)
  local file = vim.fn.expand("%:p")
  local repo_path = vim.fn.system("git rev-parse --show-toplevel"):gsub("%s+$", "")
  local base = vim.v.shell_error == 0 and repo_path or vim.fn.getcwd()
  local relative_file = file:sub(#base + 2)

  local ref
  if visual then
    local s = vim.fn.getpos("v")[2]
    local e = vim.fn.getpos(".")[2]
    if s > e then
      s, e = e, s
    end
    ref = s == e and string.format("@%s#L%d", relative_file, s)
      or string.format("@%s#L%d-L%d", relative_file, s, e)
  else
    ref = "@" .. relative_file
  end

  vim.fn.setreg("+", ref)
  vim.fn.setreg('"', ref)
  vim.notify("Copied: " .. ref)
end

vim.keymap.set("n", "<leader>cy", function()
  copy_claude_ref(false)
end, { desc = "Copy Claude Code file ref" })
vim.keymap.set({ "v", "x" }, "<leader>cy", function()
  copy_claude_ref(true)
end, { desc = "Copy Claude Code file ref (selection)" })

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
