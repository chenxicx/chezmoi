#!/usr/bin/env bash
set -euo pipefail

container_name="${CPP_DOCKER_CONTAINER:-mp-build}"
docker_bin="${CPP_DOCKER_BIN:-docker}"
workdir="${CPP_DOCKER_WORKDIR:-$PWD}"

# 按 dexc 思路执行：
# 1. 将宿主机当前目录传入容器
# 2. 容器中若该目录存在则切换到该目录，否则回退到 ~
# 3. 在目标目录启动 clangd
exec "$docker_bin" exec -i \
  -e HOST_PWD="$workdir" \
  "$container_name" \
  zsh -lc 'cd "$HOST_PWD" 2>/dev/null || cd ~; exec clangd "$@"' -- "$@"
