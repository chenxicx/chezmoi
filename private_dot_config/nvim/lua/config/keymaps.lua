-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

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
