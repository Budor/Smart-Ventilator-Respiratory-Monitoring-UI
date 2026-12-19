#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
project_root="$(cd "$script_dir/.." && pwd)"
# 兼容脚本放在项目根目录的情况
if [[ ! -f "$project_root/CMakeLists.txt" && -f "$script_dir/CMakeLists.txt" ]]; then
  project_root="$script_dir"
fi

sdk_env="${SDK_ENV:-/opt/rz-vlp/5.0.11/environment-setup-cortexa55-poky-linux}"
qtcreator_bin="${QTCREATOR:-}"

resolve_qtcreator() {
  if [[ -n "$qtcreator_bin" && -x "$qtcreator_bin" ]]; then
    return 0
  fi
  if command -v qtcreator >/dev/null 2>&1; then
    qtcreator_bin="$(command -v qtcreator)"
    return 0
  fi
  for p in /home/budor/Qt/Tools/QtCreator/bin/qtcreator \
           /opt/qtcreator/bin/qtcreator \
           /usr/bin/qtcreator; do
    if [[ -x "$p" ]]; then
      qtcreator_bin="$p"
      return 0
    fi
  done
  return 1
}

[[ -r "$sdk_env" ]] || { printf 'SDK env script not found: %s\n' "$sdk_env" >&2; exit 1; }

# Yocto SDK 的 environment-setup.d/*.sh 常引用未定义变量（如 SSL_CERT_FILE），
# 在 nounset/errexit 下会中断，故 source 期间临时关闭，完成后恢复
set +eu
# shellcheck disable=SC1090
source "$sdk_env"
set -eu

# 验证环境真的注入，而不是 source 后静默失败
if [[ -z "${OECORE_TARGET_SYSROOT:-}" ]]; then
  printf 'SDK loaded but OECORE_TARGET_SYSROOT is empty\n' >&2
  exit 1
fi

if ! resolve_qtcreator; then
  printf 'qtcreator not found. Use: QTCREATOR=/path/to/qtcreator %s\n' "$0" >&2
  exit 1
fi

# 关键：已有实例不带 SDK 环境，新启动会被单实例机制转发过去，等于没启动
qc_name="$(basename "$qtcreator_bin")"
if pgrep -x "$qc_name" >/dev/null 2>&1; then
  printf 'Qt Creator already running (pid %s). Close it first, then retry.\n' \
    "$(pgrep -x "$qc_name" | head -1)" >&2
  exit 1
fi

if [[ $# -eq 0 ]]; then
  set -- "$project_root"
fi

log_file="$(mktemp "${TMPDIR:-/tmp}/qtcreator-yocto.XXXXXX")"
nohup "$qtcreator_bin" "$@" </dev/null >"$log_file" 2>&1 &
pid=$!

# 后台进程秒退时给出日志，而不是谎报成功
sleep 0.5
if ! kill -0 "$pid" 2>/dev/null; then
  printf 'qtcreator exited immediately. Log:\n' >&2
  cat "$log_file" >&2
  exit 1
fi

printf 'Qt Creator started (PID %s)\nSDK : %s\nLog : %s\n' \
  "$pid" "$OECORE_TARGET_SYSROOT" "$log_file"

