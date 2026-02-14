return {
  {
    "NeogitOrg/neogit",
    cmd = "Neogit",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "sindrets/diffview.nvim",
    },
    opts = {
      integrations = {
        diffview = true,
      },
    },
    keys = {
      {
        "<leader>gN",
        function()
          local buf = vim.api.nvim_get_current_buf()
          local name = vim.api.nvim_buf_get_name(buf)
          local start = name ~= "" and vim.fs.dirname(name) or vim.uv.cwd()
          local git_dir = vim.fs.find(".git", { path = start, upward = true, type = "directory" })[1]

          if not git_dir then
            vim.notify("未找到 .git 目录", vim.log.levels.WARN)
            return
          end

          local root = vim.fs.dirname(git_dir)
          vim.cmd("Neogit cwd=" .. vim.fn.fnameescape(root))
        end,
        desc = "Neogit(当前Buffer仓库)",
      },
    },
  },
}
