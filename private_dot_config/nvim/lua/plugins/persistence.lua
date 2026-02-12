return {
  {
    "folke/persistence.nvim",
    opts = {
      -- 至少有一个真实文件缓冲区才保存会话
      need = 1,
      branch = true,
    },
    init = function()
      local group = vim.api.nvim_create_augroup("persistence_auto_restore", { clear = true })

      vim.api.nvim_create_autocmd("VimEnter", {
        group = group,
        callback = function()
          -- headless 场景不做自动恢复
          if #vim.api.nvim_list_uis() == 0 then
            return
          end
          if vim.v.this_session ~= "" then
            return
          end

          local argc = vim.fn.argc()
          local should_restore = false
          if argc == 0 then
            should_restore = true
          elseif argc == 1 then
            local arg = vim.fn.argv(0)
            should_restore = arg ~= "" and vim.fn.isdirectory(vim.fn.fnamemodify(arg, ":p")) == 1
          end
          if not should_restore then
            return
          end

          -- 没有可恢复会话时不加载插件，避免把目录缓冲区写成会话
          local session_dir = vim.fn.stdpath("state") .. "/sessions/"
          local session_prefix = vim.fn.getcwd():gsub("[\\/:]+", "%%")
          local session_files = vim.fn.glob(session_dir .. session_prefix .. "*.vim", false, true)
          if #session_files == 0 then
            return
          end

          -- 兼容历史会话里的 dropbar 表达式
          if type(_G.dropbar) ~= "function" then
            _G.dropbar = function()
              return ""
            end
          end

          local ok_lazy, lazy = pcall(require, "lazy")
          if ok_lazy then
            lazy.load({ plugins = { "persistence.nvim" } })
          end

          vim.schedule(function()
            local ok, persistence = pcall(require, "persistence")
            if ok then
              persistence.load()
            end
          end)
        end,
        desc = "自动恢复当前目录会话",
      })

      -- 仅目录缓冲区时不保存会话，避免污染下次恢复
      vim.api.nvim_create_autocmd("VimLeavePre", {
        group = group,
        callback = function()
          local ok, persistence = pcall(require, "persistence")
          if not ok or not persistence.active() then
            return
          end

          local real_files = vim.tbl_filter(function(buf)
            if not vim.api.nvim_buf_is_valid(buf) then
              return false
            end
            if vim.bo[buf].buftype ~= "" then
              return false
            end
            local name = vim.api.nvim_buf_get_name(buf)
            return name ~= "" and vim.fn.filereadable(name) == 1
          end, vim.api.nvim_list_bufs())

          if #real_files == 0 then
            persistence.stop()
          end
        end,
        desc = "无真实文件时跳过会话保存",
      })
    end,
  },
}
