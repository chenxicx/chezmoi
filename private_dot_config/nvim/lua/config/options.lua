-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- 中文相关：统一使用 UTF-8
vim.opt.encoding = "utf-8"
vim.opt.fileencoding = "utf-8"

-- 中文相关：自动识别常见中文文件编码（按顺序尝试）
vim.opt.fileencodings = {
  "ucs-bom",
  "utf-8",
  "gb18030",
  "gbk",
  "gb2312",
  "big5",
  "latin1",
}

-- 中文相关：帮助文档优先中文（安装了中文帮助包时生效）
vim.opt.helplang = { "cn", "en" }

-- 全局拼写检查：仅检查英文，忽略中日韩字符（中文不标红）
vim.opt.spelllang = { "en", "cjk" }

-- VSCode Neovim 场景：关闭拼写检查（不检查英文）
if vim.g.vscode then
  vim.opt.spell = false
end

-- 格式化相关：关闭保存时自动格式化（仍可手动触发）
vim.g.autoformat = false

-- 禁用相对行号，只使用绝对行号
vim.opt.relativenumber = false
vim.opt.number = true -- 保留绝对行号

-- 允许命令行模式使用系统剪贴板
-- 设置 Ctrl+v 在命令行模式下粘贴系统剪贴板内容
vim.keymap.set("c", "<C-v>", "<C-r>+", { desc = "粘贴系统剪贴板内容" })
-- 设置 Ctrl+Shift+v 在命令行模式下粘贴系统剪贴板内容（某些终端可能需要这个）
vim.keymap.set("c", "<C-S-v>", "<C-r>+", { desc = "粘贴系统剪贴板内容" })

-- C++代码缩进设置为4个空格
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "cpp", "c", "h", "hpp" },
  callback = function()
    vim.bo.tabstop = 4
    vim.bo.shiftwidth = 4
    vim.bo.expandtab = true
    vim.bo.softtabstop = 4
  end,
})

-- 配置自动缩进
vim.opt.autoindent = true -- 启用自动缩进
vim.opt.smartindent = true -- 智能缩进
vim.opt.cindent = true -- C语言风格缩进

-- 确保新行匹配当前行缩进
vim.opt.copyindent = true -- 复制前一行的缩进
vim.opt.preserveindent = true -- 尽可能保留现有的缩进结构

-- 设置缩进选项，对所有文件类型生效
vim.opt.expandtab = true -- 使用空格代替Tab
vim.opt.shiftwidth = 4 -- 默认缩进空格数
vim.opt.tabstop = 4 -- 显示Tab字符的宽度
vim.opt.softtabstop = 4 -- 编辑时Tab键宽度

-- 会话保存项：用于按目录恢复窗口、标签页、缓冲区等状态
vim.opt.sessionoptions = {
  "buffers",
  "curdir",
  "tabpages",
  "winsize",
  "help",
  "globals",
  "skiprtp",
  "folds",
}
