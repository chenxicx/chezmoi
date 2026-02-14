return {
  {
    "sindrets/diffview.nvim",
    cmd = {
      "DiffviewOpen",
      "DiffviewFileHistory",
      "DiffviewClose",
      "DiffviewFocusFiles",
      "DiffviewToggleFiles",
      "DiffviewRefresh",
      "DiffviewLog",
    },
    config = function()
      local diffview = require("diffview")
      local arg_parser = require("diffview.arg_parser")
      local command = vim.api.nvim_create_user_command

      -- 从当前 buffer 目录向上查找 .git，并返回仓库根目录
      local function current_buffer_git_root()
        local name = vim.api.nvim_buf_get_name(0)
        local start = name ~= "" and vim.fs.dirname(name) or vim.uv.cwd()
        local git_path = vim.fs.find(".git", { path = start, upward = true })[1]
        return git_path and vim.fs.dirname(git_path) or nil
      end

      local function completion(...)
        return diffview.completion(...)
      end

      -- 若未显式传 -C，则自动注入当前 buffer 对应仓库根目录
      local function with_repo_cwd(ctx)
        local args = arg_parser.scan(ctx.args).args
        for _, arg in ipairs(args) do
          if arg == "-C" or vim.startswith(arg, "-C") then
            return args
          end
        end

        local root = current_buffer_git_root()
        if not root then
          vim.notify("未找到 .git 目录", vim.log.levels.WARN)
          return nil
        end

        return vim.list_extend({ "-C" .. root }, args)
      end

      command("DiffviewOpen", function(ctx)
        local args = with_repo_cwd(ctx)
        if not args then
          return
        end
        diffview.open(args)
      end, { nargs = "*", complete = completion, force = true })

      command("DiffviewFileHistory", function(ctx)
        local args = with_repo_cwd(ctx)
        if not args then
          return
        end

        local range
        if ctx.range > 0 then
          range = { ctx.line1, ctx.line2 }
        end

        diffview.file_history(range, args)
      end, { nargs = "*", complete = completion, range = true, force = true })

      command("DiffviewClose", function()
        diffview.close()
      end, { nargs = 0, bang = true, force = true })

      command("DiffviewFocusFiles", function()
        diffview.emit("focus_files")
      end, { nargs = 0, bang = true, force = true })

      command("DiffviewToggleFiles", function()
        diffview.emit("toggle_files")
      end, { nargs = 0, bang = true, force = true })

      command("DiffviewRefresh", function()
        diffview.emit("refresh_files")
      end, { nargs = 0, bang = true, force = true })

      command("DiffviewLog", function()
        vim.cmd(("sp %s | norm! G"):format(vim.fn.fnameescape(DiffviewGlobal.logger.outfile)))
      end, { nargs = 0, bang = true, force = true })
    end,
  },
}
