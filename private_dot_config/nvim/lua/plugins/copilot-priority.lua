return {
  {
    "saghen/blink.cmp",
    optional = true,
    opts = function(_, opts)
      opts.sources = opts.sources or {}
      opts.sources.default = opts.sources.default or {}

      -- 将 copilot 放到默认来源首位，提升展示优先级
      for i = #opts.sources.default, 1, -1 do
        if opts.sources.default[i] == "copilot" then
          table.remove(opts.sources.default, i)
        end
      end
      table.insert(opts.sources.default, 1, "copilot")

      opts.sources.providers = opts.sources.providers or {}
      opts.sources.providers.copilot = vim.tbl_deep_extend("force", opts.sources.providers.copilot or {}, {
        score_offset = 2000,
      })
    end,
  },
}
