#!/usr/bin/env bash
set -euo pipefail

use_absolute_path=0

usage() {
  echo "用法: $0 [--absolute|-a] <目录> <compile_commands.json路径>" >&2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -a|--absolute)
      use_absolute_path=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "错误: 未知选项: $1" >&2
      usage
      exit 1
      ;;
    *)
      break
      ;;
  esac
done

if [[ $# -ne 2 ]]; then
  usage
  exit 1
fi

target_dir="$1"
compile_json="$2"

if [[ ! -d "$target_dir" ]]; then
  echo "错误: 目录不存在: $target_dir" >&2
  exit 1
fi

if [[ ! -f "$compile_json" ]]; then
  echo "错误: 文件不存在: $compile_json" >&2
  exit 1
fi

if [[ "$(basename "$compile_json")" != "compile_commands.json" ]]; then
  echo "错误: 第二个参数必须是 compile_commands.json 文件路径" >&2
  exit 1
fi

target_dir_abs="$(cd "$target_dir" && pwd -P)"
compile_json_abs="$(cd "$(dirname "$compile_json")" && pwd -P)/$(basename "$compile_json")"
compile_db_dir_abs="$(dirname "$compile_json_abs")"
clangd_file="$target_dir_abs/.clangd"

if (( use_absolute_path == 1 )); then
  compile_db_dir_for_clangd="$compile_db_dir_abs"
  path_mode="绝对路径"
else
  compile_db_dir_for_clangd="$(python3 -c 'import os, sys; print(os.path.relpath(sys.argv[2], sys.argv[1]))' "$target_dir_abs" "$compile_db_dir_abs")"
  path_mode="相对路径"
fi

if [[ -f "$clangd_file" ]]; then
  backup_file="${clangd_file}.bak.$(date +%Y%m%d%H%M%S)"
  cp "$clangd_file" "$backup_file"
  echo "检测到已存在 .clangd，已备份到: $backup_file"
fi

cat >"$clangd_file" <<EOF
CompileFlags:
  CompilationDatabase: "$compile_db_dir_for_clangd"
EOF

echo "已生成: $clangd_file"
echo "clangd 将使用编译数据库目录(${path_mode}): $compile_db_dir_for_clangd"
