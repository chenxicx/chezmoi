return {
  {
    "fei6409/log-highlight.nvim",
    opts = {
      extension = { "log" },
      pattern = {
        ".*_log",
        ".*/logs/.*",
      },
      keyword = {
        error = { "ERROR", "FATAL", "ERR" },
        warning = { "WARN", "WARNING" },
        info = { "INFO" },
        debug = { "DEBUG", "TRACE" },
      },
    },
  },
}
