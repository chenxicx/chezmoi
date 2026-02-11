#!/usr/bin/env bash
set -euo pipefail

container_name="${CPP_DOCKER_CONTAINER:-mp-build}"
docker_bin="${CPP_DOCKER_BIN:-docker}"
workdir="${CPP_DOCKER_WORKDIR:-$PWD}"

container_state="$("$docker_bin" inspect -f '{{.State.Running}}' "$container_name" 2>/dev/null || true)"
if [[ "$container_state" == "true" ]]; then
  exec "$docker_bin" exec -i -w "$workdir" "$container_name" cmake "$@"
fi

if command -v cmake >/dev/null 2>&1; then
  echo "警告: 容器 ${container_name} 未运行，已回退到本机 cmake" >&2
  exec cmake "$@"
fi

echo "错误: 容器 ${container_name} 未运行，且本机未找到 cmake" >&2
exit 1
