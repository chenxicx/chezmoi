local M = {}

local uv = vim.uv or vim.loop

local function join_path(left, right)
  return left:gsub("/+$", "") .. "/" .. right:gsub("^/+", "")
end

local function is_file(path)
  local stat = uv.fs_stat(path)
  return stat ~= nil and stat.type == "file"
end

local function normalize(path)
  return vim.fs.normalize(vim.fn.fnamemodify(path, ":p"))
end

local function dirname(path)
  return vim.fs.dirname(path)
end

local function is_absolute(path)
  return path:sub(1, 1) == "/" or path:match("^%a:[/\\]") ~= nil
end

local function trim(text)
  return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function strip_quotes(text)
  if #text < 2 then
    return text
  end

  local first = text:sub(1, 1)
  local last = text:sub(-1)
  if (first == '"' and last == '"') or (first == "'" and last == "'") then
    return text:sub(2, -2)
  end

  return text
end

local function parse_clangd_compilation_database(clangd_path)
  local file = io.open(clangd_path, "r")
  if not file then
    return nil
  end

  for line in file:lines() do
    local raw = line:match("^%s*CompilationDatabase:%s*(.-)%s*$")
    if raw and raw ~= "" then
      file:close()
      raw = raw:gsub("%s+#.*$", "")
      raw = strip_quotes(trim(raw))
      if raw ~= "" then
        return raw
      end
      return nil
    end
  end

  file:close()
  return nil
end

local function resolve_compile_commands(cwd, compilation_database)
  local path = compilation_database
  if not is_absolute(path) then
    path = join_path(cwd, path)
  end

  path = normalize(path)

  if path:match("compile_commands%.json$") then
    if is_file(path) then
      return path
    end
    return nil
  end

  local compile_commands = join_path(path, "compile_commands.json")
  if is_file(compile_commands) then
    return normalize(compile_commands)
  end

  return nil
end

local function resolve_source_from_cache(build_dir)
  local cache_path = join_path(build_dir, "CMakeCache.txt")
  if not is_file(cache_path) then
    return nil
  end

  local file = io.open(cache_path, "r")
  if not file then
    return nil
  end

  for line in file:lines() do
    local source_dir = line:match("^CMAKE_HOME_DIRECTORY:INTERNAL=(.+)$")
    if source_dir then
      file:close()
      source_dir = normalize(source_dir)
      if is_file(join_path(source_dir, "CMakeLists.txt")) then
        return source_dir
      end
      return nil
    end
  end

  file:close()
  return nil
end

local function resolve_source_by_parent(build_dir)
  local current = normalize(build_dir)

  for _ = 1, 10 do
    if is_file(join_path(current, "CMakeLists.txt")) then
      return current
    end

    local parent = dirname(current)
    if not parent or parent == current then
      break
    end
    current = parent
  end

  return nil
end

local function resolve_from_clangd(cwd)
  local clangd_path = join_path(cwd, ".clangd")
  if not is_file(clangd_path) then
    return nil
  end

  local compilation_database = parse_clangd_compilation_database(clangd_path)
  if not compilation_database then
    return nil
  end

  local compile_commands = resolve_compile_commands(cwd, compilation_database)
  if not compile_commands then
    return nil
  end

  local build_dir = dirname(compile_commands)
  local source_dir = resolve_source_from_cache(build_dir) or resolve_source_by_parent(build_dir)
  if not source_dir then
    return nil
  end

  return {
    source_dir = source_dir,
    build_dir = build_dir,
    compile_commands = compile_commands,
    reason = "clangd",
  }
end

function M.resolve_project(cwd)
  local current = normalize(cwd or uv.cwd())

  if is_file(join_path(current, "CMakeLists.txt")) then
    local from_clangd = resolve_from_clangd(current)
    return {
      source_dir = current,
      build_dir = from_clangd and from_clangd.build_dir or nil,
      compile_commands = from_clangd and from_clangd.compile_commands or nil,
      reason = "cwd",
    }
  end

  return resolve_from_clangd(current)
end

return M
