#!/usr/bin/env bash
set -euo pipefail

container_name="${CPP_DOCKER_CONTAINER:-mp-build}"
source_dir="${CPP_SOURCE_DIR:-/home/xichen/ws/muxin/mp_code_0/mxm_navigation}"
build_dir="${CPP_BUILD_DIR:-/home/xichen/ws/muxin/mp_code_0/mxm_navigation/vs-build/Debug}"
extra_cmake_args=()

usage() {
  echo "用法: $0 [-c 容器名] [-s 源码目录] [-b 构建目录] [-a CMake参数]" >&2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -c|--container)
      container_name="${2:-}"
      shift 2
      ;;
    -s|--source)
      source_dir="${2:-}"
      shift 2
      ;;
    -b|--build)
      build_dir="${2:-}"
      shift 2
      ;;
    -a|--arg)
      extra_cmake_args+=("${2:-}")
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "错误: 未知参数: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ -z "$container_name" || -z "$source_dir" || -z "$build_dir" ]]; then
  echo "错误: 容器名、源码目录、构建目录不能为空" >&2
  usage
  exit 1
fi

exec docker exec -i "$container_name" cmake \
  -S "$source_dir" \
  -B "$build_dir" \
  -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
  "${extra_cmake_args[@]}"
