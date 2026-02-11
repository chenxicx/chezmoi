local resolver = require("config.cmake_resolver")
local uv = vim.uv or vim.loop

local state = {
  project = nil,
}

local function detect_project()
  state.project = resolver.resolve_project(uv.cwd())
  return state.project
end

return {
  {
    "Civitasv/cmake-tools.nvim",
    lazy = true,
    init = function()
      local loaded = false

      local function try_load()
        if loaded then
          return
        end

        local project = detect_project()
        if project and project.source_dir then
          require("lazy").load({ plugins = { "cmake-tools.nvim" } })
          loaded = true
        end
      end

      try_load()

      vim.api.nvim_create_autocmd("DirChanged", {
        callback = function()
          if loaded then
            detect_project()
            return
          end
          try_load()
        end,
      })
    end,
    opts = function()
      local project = state.project or detect_project()
      local source_dir = project and project.source_dir or uv.cwd()
      local build_dir = vim.env.CPP_BUILD_DIR or (project and project.build_dir) or (source_dir .. "/build")
      local config_dir = vim.fn.stdpath("config")

      return {
        cmake_command = config_dir .. "/scripts/cmake-docker.sh",
        ctest_command = config_dir .. "/scripts/ctest-docker.sh",
        cmake_generate_options = { "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON" },
        cmake_build_directory = build_dir,
        cmake_compile_commands_options = {
          action = "none",
        },
        cmake_executor = {
          name = "terminal",
          opts = {
            split_direction = "horizontal",
            split_size = 12,
          },
        },
        cmake_runner = {
          name = "terminal",
          opts = {
            split_direction = "horizontal",
            split_size = 12,
          },
        },
        _resolved_source_dir = source_dir,
      }
    end,
    config = function(_, opts)
      local source_dir = opts._resolved_source_dir
      opts._resolved_source_dir = nil

      local current_cwd = uv.cwd()
      local switched = false

      if source_dir and source_dir ~= current_cwd then
        vim.fn.chdir(source_dir)
        switched = true
      end

      require("cmake-tools").setup(opts)

      if switched then
        vim.fn.chdir(current_cwd)
      end
    end,
  },
}
