return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        clangd = {
          cmd = {
            vim.fn.stdpath("config") .. "/scripts/clangd-docker.sh",
            "--background-index",
            "--clang-tidy",
            "--completion-style=detailed",
            "--header-insertion=iwyu",
            "--inlay-hints=false", -- 禁用内联提示，包括参数名称
          },
          root_dir = function(bufnr, on_dir)
            local util = require("lspconfig.util")
            local fname = vim.api.nvim_buf_get_name(bufnr)
            on_dir(util.root_pattern(".clangd", "compile_commands.json")(fname) or util.find_git_ancestor(fname))
          end,
          single_file_support = true,
        },
      },
    },
  },
}
