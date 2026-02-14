-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

-- 从当前 buffer 目录向上查找 .git，并返回仓库根目录
local function current_buffer_git_root()
  local name = vim.api.nvim_buf_get_name(0)
  local start = name ~= "" and vim.fs.dirname(name) or vim.uv.cwd()
  local git_dir = vim.fs.find(".git", { path = start, upward = true, type = "directory" })[1]
  return git_dir and vim.fs.dirname(git_dir) or nil
end

local function lazygit_log_for_current_buffer_repo()
  local root = current_buffer_git_root()
  if not root then
    vim.notify("未找到 .git 目录", vim.log.levels.WARN)
    return
  end
  if vim.fn.executable("lazygit") ~= 1 then
    vim.notify("未安装 lazygit", vim.log.levels.ERROR)
    return
  end
  Snacks.lazygit.log({ cwd = root })
end

local function lazygit_open_for_current_buffer_repo()
  local root = current_buffer_git_root()
  if not root then
    vim.notify("未找到 .git 目录", vim.log.levels.WARN)
    return
  end
  if vim.fn.executable("lazygit") ~= 1 then
    vim.notify("未安装 lazygit", vim.log.levels.ERROR)
    return
  end
  Snacks.lazygit({ cwd = root })
end

map("n", "<leader>df", vim.diagnostic.open_float, { desc = "行诊断浮窗" })
map("n", "<leader>dt", "<cmd>TinyInlineDiag toggle<cr>", { desc = "切换内联诊断" })
map("n", "<leader>de", "<cmd>TinyInlineDiag enable<cr>", { desc = "启用内联诊断" })
map("n", "<leader>dd", "<cmd>TinyInlineDiag disable<cr>", { desc = "禁用内联诊断" })

local function run_in_split(cmd)
  vim.cmd("botright 12split")
  vim.fn.termopen(cmd)
  vim.cmd("startinsert")
end

local config_dir = vim.fn.stdpath("config")
map("n", "<leader>mg", function()
  run_in_split({ config_dir .. "/scripts/docker-ccdb.sh" })
end, { desc = "Docker 生成编译数据库" })

map("n", "<leader>mb", function()
  run_in_split({ config_dir .. "/scripts/docker-build.sh" })
end, { desc = "Docker 编译代码" })

map("n", "<leader>me", function()
  run_in_split({ "docker", "exec", "-it", (vim.env.CPP_DOCKER_CONTAINER or "mp-build"), "/bin/zsh" })
end, { desc = "进入 Docker 容器" })

map("n", "<leader>mG", "<cmd>CMakeGenerate<cr>", { desc = "CMake 生成(Docker)" })
map("n", "<leader>mB", "<cmd>CMakeBuild<cr>", { desc = "CMake 编译(Docker)" })
map("n", "<leader>mT", "<cmd>CMakeRunTest<cr>", { desc = "CMake 测试(Docker)" })
map("n", "<leader>mC", "<cmd>CMakeSelectCwd<cr>", { desc = "CMake 切换源码目录" })
map("n", "<leader>mS", "<cmd>CMakeTargetSettingsAuto<cr>", { desc = "CMake 目标设置(自动修正cwd)" })
map("n", "<leader>mt", "<cmd>CMakeSelectBuildTarget<cr>", { desc = "CMake 选择构建目标" })
map("n", "<leader>mq", "<cmd>CMakeQuickBuild<cr>", { desc = "CMake 快速构建目标" })

-- LazyGit 日志：按当前 buffer 向上递归找 .git
map("n", "<leader>gl", lazygit_log_for_current_buffer_repo, { desc = "Lazygit Log(当前Buffer仓库)" })
map("n", "<leader>gL", lazygit_log_for_current_buffer_repo, { desc = "Lazygit Log(当前Buffer仓库)" })
map("n", "<leader>gg", lazygit_open_for_current_buffer_repo, { desc = "Lazygit(当前Buffer仓库)" })
map("n", "<leader>gG", lazygit_open_for_current_buffer_repo, { desc = "Lazygit(当前Buffer仓库)" })

-- 可视模式复制：@绝对路径#L起始-结束
local function copy_visual_path_with_range()
  local file = vim.fn.expand("%:p")
  if file == "" then
    vim.notify("当前缓冲区没有文件路径", vim.log.levels.WARN)
    return
  end

  -- 使用可视模式实时端点，避免 '< 和 '> 标记滞后导致行号错误
  local l1 = vim.fn.line("v")
  local l2 = vim.fn.line(".")
  if l1 > l2 then
    l1, l2 = l2, l1
  end

  local text
  if l1 == l2 then
    text = string.format("@%s#L%d", file, l1)
  else
    text = string.format("@%s#L%d-%d", file, l1, l2)
  end

  vim.fn.setreg("+", text)
  vim.fn.setreg('"', text)

  -- 复制后退出可视模式
  local esc = vim.api.nvim_replace_termcodes("<Esc>", true, false, true)
  vim.api.nvim_feedkeys(esc, "nx", false)

  vim.notify("已复制: " .. text, vim.log.levels.INFO)
end

map("x", "<leader>yp", copy_visual_path_with_range, { desc = "复制绝对路径+行范围" })
map("x", "<leader>yP", copy_visual_path_with_range, { desc = "复制绝对路径+行范围" })
