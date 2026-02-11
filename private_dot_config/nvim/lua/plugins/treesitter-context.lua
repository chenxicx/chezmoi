return {
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = "VeryLazy",
    opts = {
      mode = "topline",
      max_lines = 3,
      multiline_threshold = 20,
      trim_scope = "outer",
    },
    keys = {
      { "<leader>uC", "<cmd>TSContextToggle<cr>", desc = "切换函数上下文固定显示" },
    },
  },
}
