local M = {}

-- Build Git file tree and return ordered file list
local function build_git_file_tree()
  -- Lấy danh sách các file thay đổi từ git
  local handle =
    io.popen("git diff --name-only; git diff --name-only --cached; git ls-files --others --exclude-standard")
  local files = handle:read("*a")
  handle:close()

  -- Tách file thành danh sách
  local file_list = {}
  for file in files:gmatch("[^\r\n]+") do
    table.insert(file_list, file)
  end

  -- Lấy file hiện tại
  local current_file = vim.api.nvim_buf_get_name(0)
  if current_file and current_file ~= "" then
    -- Convert thành relative path nếu trong working dir
    local cwd = vim.fn.getcwd()
    if vim.startswith(current_file, cwd) then
      current_file = current_file:sub(#cwd + 2)
    end
    current_file = current_file:gsub("\\", "/") -- Normalize Windows path
    table.insert(file_list, current_file)
  end

  -- Loại bỏ dòng trống và duplicate
  local unique_files = {}
  for _, file in ipairs(file_list) do
    if file ~= "" then
      unique_files[file] = true
    end
  end

  -- Danh sách các file đã làm sạch
  local cleaned_files = {}
  for file, _ in pairs(unique_files) do
    table.insert(cleaned_files, file)
  end

  -- Tạo cây thư mục
  local tree = { root = {} }

  local function insert_into_tree(tree, path)
    local parts = {}
    for part in path:gmatch("[^/]+") do
      table.insert(parts, part)
    end
    local current = tree
    for i, part in ipairs(parts) do
      if not current[part] then
        if i == #parts then
          current[part] = true -- File
        else
          current[part] = {} -- Folder
        end
      end
      current = current[part]
    end
  end

  for _, file in ipairs(cleaned_files) do
    insert_into_tree(tree.root, file)
  end

  -- Thu thập danh sách file theo folder trước, file sau
  local all_file_paths = {}

  local function collect_files(tree, current_path)
    current_path = current_path or ""

    local folders = {}
    local files = {}

    for key, value in pairs(tree) do
      if type(value) == "table" then
        table.insert(folders, key)
      else
        table.insert(files, key)
      end
    end

    table.sort(folders)
    table.sort(files)

    for _, folder in ipairs(folders) do
      collect_files(tree[folder], current_path .. folder .. "/")
    end

    for _, file in ipairs(files) do
      table.insert(all_file_paths, current_path .. file)
    end
  end

  collect_files(tree.root)
  return all_file_paths
end

-- Core function: move next/prev
local function move_git_file(direction)
  local files = build_git_file_tree()
  if #files == 0 then
    print("No Git changed files found")
    return
  end

  local current_file = vim.api.nvim_buf_get_name(0)
  local cwd = vim.fn.getcwd()
  if vim.startswith(current_file, cwd) then
    current_file = current_file:sub(#cwd + 2)
  end
  current_file = current_file:gsub("\\", "/") -- Normalize Windows path

  local current_index = nil

  for i, path in ipairs(files) do
    if path == current_file then
      current_index = i
      break
    end
  end

  if not current_index then
    -- print("Current file not found, jump to beginning or end.")
    if direction > 0 then
      current_index = 0 -- Trước file đầu tiên
    else
      current_index = #files + 1 -- Sau file cuối cùng
    end
  end

  local target_index = current_index + direction
  if target_index < 1 or target_index > #files then
    -- print("No more files in that direction.")
    return
  end

  local target_file = files[target_index]
  vim.cmd("edit " .. vim.fn.fnameescape(target_file))
end

-- Public APIs

-- Jump to the first file in the Git file list
M.first_git_file = function()
  local files = build_git_file_tree()
  if #files == 0 then
    print("No Git changed files found")
    return
  end
  vim.cmd("edit " .. vim.fn.fnameescape(files[1]))
end

-- Jump to the last file in the Git file list
M.last_git_file = function()
  local files = build_git_file_tree()
  if #files == 0 then
    print("No Git changed files found")
    return
  end
  vim.cmd("edit " .. vim.fn.fnameescape(files[#files]))
end

M.next_git_file = function()
  move_git_file(1)
end

M.prev_git_file = function()
  move_git_file(-1)
end

return M
