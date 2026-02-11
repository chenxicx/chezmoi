#!/usr/bin/env bash
set -euo pipefail

container_name="${CPP_DOCKER_CONTAINER:-mp-build}"
build_dir="${CPP_BUILD_DIR:-/home/xichen/ws/muxin/mp_code_0/mxm_navigation/vs-build/Debug}"
build_target="${CPP_BUILD_TARGET:-}"
parallel_jobs="${CPP_BUILD_JOBS:-}"

usage() {
  echo "用法: $0 [-c 容器名] [-b 构建目录] [-t target] [-j 并行数]" >&2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -c|--container)
      container_name="${2:-}"
      shift 2
      ;;
    -b|--build)
      build_dir="${2:-}"
      shift 2
      ;;
    -t|--target)
      build_target="${2:-}"
      shift 2
      ;;
    -j|--jobs)
      parallel_jobs="${2:-}"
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

if [[ -z "$container_name" || -z "$build_dir" ]]; then
  echo "错误: 容器名与构建目录不能为空" >&2
  usage
  exit 1
fi

build_cmd=(cmake --build "$build_dir")
if [[ -n "$build_target" ]]; then
  build_cmd+=(--target "$build_target")
fi

if [[ -n "$parallel_jobs" ]]; then
  build_cmd+=(--parallel "$parallel_jobs")
else
  build_cmd+=(--parallel)
fi

exec docker exec -it "$container_name" "${build_cmd[@]}"
