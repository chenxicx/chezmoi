return {
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "onedark",
    },
  },
  {
    "navarasu/onedark.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "dark",
      highlights = {
        ["@lsp.type.parameter.cpp"] = { fg = "#d19a66" },
        ["@lsp.type.parameter.c"] = { fg = "#d19a66" },
        ["@variable.parameter.cpp"] = { fg = "#d19a66" },
        ["@variable.parameter.c"] = { fg = "#d19a66" },

        ["@lsp.type.property.cpp"] = { fg = "#ef596f" },
        ["@lsp.type.field.cpp"] = { fg = "#ef596f" },
        ["@lsp.type.property.c"] = { fg = "#ef596f" },
        ["@lsp.type.field.c"] = { fg = "#ef596f" },
        ["@lsp.typemod.variable.member.cpp"] = { fg = "#ef596f" },
        ["@lsp.typemod.variable.member.c"] = { fg = "#ef596f" },
        ["@variable.member.cpp"] = { fg = "#ef596f" },
        ["@variable.member.c"] = { fg = "#ef596f" },
        ["@property.cpp"] = { fg = "#ef596f" },
        ["@property.c"] = { fg = "#ef596f" },
      },
    },
    config = function(_, opts)
      require("onedark").setup(opts)
      require("onedark").load()
    end,
  },
}
