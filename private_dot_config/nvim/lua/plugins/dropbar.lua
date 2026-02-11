local function dropbar_enabled(buf, win, _)
  local ft = vim.bo[buf].filetype
  local bt = vim.bo[buf].buftype
  if bt ~= "" then
    return false
  end

  local ignore_ft = {
    "help",
    "lazy",
    "mason",
    "snacks_dashboard",
    "neo-tree",
    "Trouble",
    "trouble",
    "qf",
  }

  if vim.tbl_contains(ignore_ft, ft) then
    return false
  end

  return vim.api.nvim_win_get_config(win).zindex == nil
end

return {
  {
    "Bekaboo/dropbar.nvim",
    event = "BufReadPost",
    opts = {
      bar = {
        enable = dropbar_enabled,
      },
    },
    keys = {
      {
        "<leader>;",
        function()
          require("dropbar.api").pick()
        end,
        desc = "选择符号路径",
      },
      {
        "[;",
        function()
          require("dropbar.api").goto_context_start()
        end,
        desc = "跳到当前上下文开头",
      },
      {
        "];",
        function()
          require("dropbar.api").select_next_context()
        end,
        desc = "选择下一个上下文",
      },
    },
  },
}
