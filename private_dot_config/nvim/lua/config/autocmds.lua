-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

if vim.g.vscode then
  pcall(vim.api.nvim_del_augroup_by_name, "lazyvim_wrap_spell")
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "*",
    callback = function()
      vim.opt_local.spell = false
    end,
    desc = "VSCode 下禁用拼写检查",
  })
end

local diagnostic_signs = {
  Error = " ",
  Warn = " ",
  Hint = " ",
  Info = " ",
}

for kind, icon in pairs(diagnostic_signs) do
  local hl = "DiagnosticSign" .. kind
  vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
end

vim.diagnostic.config({
  severity_sort = true,
  update_in_insert = false,
  underline = true,
  signs = true,
  virtual_text = false,
  float = {
    border = "rounded",
    source = "if_many",
  },
})

local function ensure_cmake_tools()
  local ok, cmake_tools = pcall(require, "cmake-tools")
  if ok then
    return cmake_tools
  end

  local ok_lazy, lazy = pcall(require, "lazy")
  if ok_lazy then
    lazy.load({ plugins = { "cmake-tools.nvim" } })
  end

  ok, cmake_tools = pcall(require, "cmake-tools")
  if ok then
    return cmake_tools
  end

  vim.notify("cmake-tools.nvim 未加载", vim.log.levels.ERROR)
  return nil
end

local function cmake_target_settings_auto(opts)
  local cmake_tools = ensure_cmake_tools()
  if not cmake_tools then
    return
  end

  local args = (opts and opts.fargs) or {}
  if cmake_tools.is_cmake_project() then
    cmake_tools.target_settings({ fargs = args })
    return
  end

  local project = require("config.cmake_resolver").resolve_project((vim.uv or vim.loop).cwd())
  if not (project and project.source_dir) then
    vim.notify("未找到可用的 CMake 项目目录", vim.log.levels.ERROR)
    return
  end

  cmake_tools.select_cwd({ args = project.source_dir })

  local window_ok, cmake_window = pcall(require, "cmake-tools.window")
  local attempts = 0
  local max_attempts = 80

  local function try_open()
    attempts = attempts + 1
    cmake_tools.target_settings({ fargs = args })

    if window_ok and cmake_window.is_open() then
      return
    end

    if attempts >= max_attempts then
      vim.notify("已自动切换 CMake cwd，请手动再执行一次 :CMakeTargetSettings", vim.log.levels.WARN)
      return
    end

    vim.defer_fn(try_open, 250)
  end

  vim.defer_fn(try_open, 250)
end

vim.api.nvim_create_user_command("CMakeTargetSettingsAuto", cmake_target_settings_auto, {
  nargs = "*",
  desc = "自动修正 CMake cwd 并打开 TargetSettings",
})

-- 使用 Snacks.terminal 管理多终端（支持编号终端）
local snacks_terminal_slot = 1

local function get_snacks()
  if _G.Snacks then
    return _G.Snacks
  end
  local ok, snacks = pcall(require, "snacks")
  if ok then
    return snacks
  end
  return nil
end

local function toggle_snacks_terminal(slot)
  local snacks = get_snacks()
  if not (snacks and snacks.terminal) then
    vim.notify("snacks.nvim 未加载", vim.log.levels.ERROR)
    return
  end
  snacks_terminal_slot = math.max(1, slot or snacks_terminal_slot)
  snacks.terminal(nil, { count = snacks_terminal_slot })
end

-- Ctrl+\ 作为主终端开关；可用数字前缀指定编号，如 2<C-\>
vim.keymap.set({ "n", "t" }, [[<C-\>]], function()
  local slot = vim.v.count > 0 and vim.v.count or snacks_terminal_slot
  toggle_snacks_terminal(slot)
end, { noremap = true, silent = true, desc = "打开/折叠终端(支持编号)" })

-- 多终端管理快捷键
vim.keymap.set("n", "<leader>tt", function()
  toggle_snacks_terminal(snacks_terminal_slot)
end, { noremap = true, silent = true, desc = "终端: 切换当前编号" })

vim.keymap.set("n", "<leader>tn", function()
  toggle_snacks_terminal(snacks_terminal_slot + 1)
end, { noremap = true, silent = true, desc = "终端: 下一个编号" })

vim.keymap.set("n", "<leader>tp", function()
  toggle_snacks_terminal(math.max(1, snacks_terminal_slot - 1))
end, { noremap = true, silent = true, desc = "终端: 上一个编号" })

vim.keymap.set("n", "<leader>tq", function()
  local snacks = get_snacks()
  if not (snacks and snacks.terminal and snacks.terminal.list) then
    vim.notify("snacks.nvim 未加载", vim.log.levels.ERROR)
    return
  end
  for _, term in ipairs(snacks.terminal.list()) do
    if term and term.hide then
      term:hide()
    end
  end
end, { noremap = true, silent = true, desc = "终端: 折叠全部" })

vim.keymap.set("n", "<leader>tl", function()
  local snacks = get_snacks()
  if not (snacks and snacks.terminal and snacks.terminal.list) then
    vim.notify("snacks.nvim 未加载", vim.log.levels.ERROR)
    return
  end

  local terms = snacks.terminal.list()
  if #terms == 0 then
    vim.notify("当前没有可用终端", vim.log.levels.INFO)
    return
  end

  local items = {}
  for _, term in ipairs(terms) do
    local buf = term.buf
    if buf and vim.api.nvim_buf_is_valid(buf) then
      local meta = vim.b[buf].snacks_terminal or {}
      local slot = meta.id or "?"
      local name = vim.fn.bufname(buf)
      table.insert(items, {
        term = term,
        buf = buf,
        label = string.format("[%s] buf:%d %s", slot, buf, name),
      })
    end
  end

  table.sort(items, function(a, b)
    return a.label < b.label
  end)

  vim.ui.select(items, {
    prompt = "选择终端",
    format_item = function(item)
      return item.label
    end,
  }, function(choice)
    if not choice then
      return
    end
    if choice.term and choice.term.show then
      choice.term:show()
      if vim.api.nvim_get_current_buf() == choice.buf then
        vim.cmd("startinsert")
      end
      return
    end
    vim.cmd("buffer " .. choice.buf)
  end)
end, { noremap = true, silent = true, desc = "终端: 查看列表" })

-- 添加终端模式下粘贴快捷键 Ctrl+Shift+V
vim.keymap.set("t", "<C-S-v>", "<C-\\><C-N>\"+pi", { noremap = true, silent = true, desc = "从系统剪贴板粘贴" })
-- 终端模式下按两次 Esc 进入 Normal 模式
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { noremap = true, silent = true, desc = "终端进入 Normal 模式" })

-- 添加快捷键将当前搜索结果填充到 Quickfix 列表
vim.keymap.set("n", "<leader>sL", function()
  local last_search = vim.fn.getreg('/')
  if last_search == "" or last_search == vim.NIL then
    vim.notify("没有最近的搜索模式可供列表显示", vim.log.levels.WARN)
    return
  end
  -- 为 vimgrep 转义搜索模式中的 /
  local pattern = vim.fn.substitute(last_search, '/', '\\/', 'g')
  -- 使用 vimgrep 查找匹配项并填充 Quickfix 列表，不自动跳转到第一个匹配 (j flag)
  -- silent! 避免在没有匹配时 vimgrep 可能产生的错误或消息 (尽管通常它只是不填充列表)
  vim.cmd("silent! vimgrep /" .. pattern .. "/gj %")
  -- 获取 Quickfix 列表
  local qf_list = vim.fn.getqflist()
  if #qf_list > 0 then
    vim.cmd("copen") -- 打开 Quickfix 窗口
    vim.notify("搜索结果已填充到 Quickfix 列表 (" .. #qf_list .. " 项)", vim.log.levels.INFO)
  else
    vim.notify("在当前文件中未找到与 '" .. last_search .. "' 匹配的结果", vim.log.levels.INFO)
  end
end, { desc = "用 Quickfix 列表显示当前搜索结果" })
