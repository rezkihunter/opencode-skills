#!/usr/bin/env bash
# FULL SETUP: semua skill di skills/ + ctx fullstack (plugin context-mode).
# Pakai: ./setup.sh [--global|--project]
#   --global    skill ke ~/.config/opencode/skills/ (default, plugin ctx memang global)
#   --project   skill ke <folder-ini>/.opencode/skills/, plugin ctx tetap global
# Idempotent: aman dijalankan ulang. Config lama selalu dibackup sebelum diubah.
set -euo pipefail

MODE="global"
case "${1:-}" in
  ""|--global) MODE="global" ;;
  --project)   MODE="project" ;;
  -h|--help)
    echo "Pakai: ./setup.sh [--global|--project]"
    echo "Full setup: pasang semua skills/* + plugin ctx (context-mode), lalu verifikasi."
    echo "  (tanpa argumen / --global) skill global + ctx"
    echo "  --project                   skill khusus folder ini + ctx (global)"
    exit 0 ;;
  *)
    echo "Argumen tidak dikenal: $1 (coba --help)" >&2
    exit 1 ;;
esac

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "== 1/3 Cek prasyarat =="
if ! command -v opencode >/dev/null 2>&1; then
  echo "ERROR: opencode tidak ditemukan di PATH. Pasang OpenCode dulu (https://opencode.ai/), lalu jalankan lagi." >&2
  exit 1
fi
echo "opencode: $(opencode --version 2>/dev/null | head -n 1)"

echo "== 2/3 Pasang skills (structured-workflow + ctx-*) =="
if [ "$MODE" = "project" ]; then
  "$REPO_DIR/install.sh" --project
else
  "$REPO_DIR/install.sh" --global
fi

echo "== 3/3 Pasang ctx fullstack (plugin context-mode) =="

plugin_terdaftar() {
  # Output `opencode plugin list` bisa ke stdout atau stderr, layani keduanya.
  local out
  out="$(timeout 30 opencode plugin list 2>&1 || true)"
  printf '%s' "$out" | grep -qi "context-mode"
}

pasang_manual() {
  echo "Fallback manual: npm i -g context-mode + gabung config..."
  if ! command -v npm >/dev/null 2>&1; then
    echo "ERROR: npm tidak ada. Pasang Node.js dulu (butuh untuk jalur manual ini)," >&2
    echo "atau pasang plugin-nya manual: opencode plugin add context-mode" >&2
    exit 1
  fi
  local pkg_dir node_bin config stamp
  pkg_dir="$(npm root -g)/context-mode"
  if [ ! -f "$pkg_dir/server.mjs" ]; then
    npm i -g context-mode
  fi
  node_bin="$(command -v node || echo node)"
  config="$HOME/.config/opencode/opencode.json"
  mkdir -p "$(dirname "$config")"
  stamp="$(date +%Y%m%d-%H%M%S)"
  if [ -f "$config" ]; then
    cp "$config" "$config.bak-$stamp"
    echo "Backup config lama: $config.bak-$stamp"
  fi
  if ! PKG_DIR="$pkg_dir" NODE_BIN="$node_bin" CONFIG="$config" python3 - <<'PY'
import json, os
config = os.environ["CONFIG"]; pkg = os.environ["PKG_DIR"]; node = os.environ["NODE_BIN"]
try:
    with open(config) as f: cfg = json.load(f)
except FileNotFoundError:
    cfg = {}
plugins = cfg.setdefault("plugins", [])
if pkg not in plugins: plugins.append(pkg)
servers = cfg.setdefault("mcp", {}).setdefault("servers", {})
servers["context-mode"] = {"type": "local", "command": [node, pkg + "/server.mjs", "--agent", "opencode"]}
with open(config, "w") as f: json.dump(cfg, f, indent=2); f.write("\n")
PY
  then
    echo "ERROR: config $config tidak bisa di-parse JSON. Pulihkan dari backup di atas," >&2
    echo "atau gabungkan manual mengikuti README bagian 'ctx fullstack'." >&2
    exit 1
  fi
  echo "Config digabung (plugin + MCP context-mode). Kunci lain tidak diubah."
}

if plugin_terdaftar; then
  echo "context-mode sudah terdaftar sebagai plugin, lewati pemasangan."
else
  echo "Memasang via: opencode plugin add context-mode"
  if opencode plugin add context-mode; then
    echo "Plugin context-mode terpasang via opencode plugin add."
  else
    echo "opencode plugin add gagal, lanjut fallback manual..."
    pasang_manual
  fi
fi

echo "== Verifikasi =="
if plugin_terdaftar; then
  echo "OK: context-mode terdaftar di opencode plugin list."
else
  echo "PERINGATAN: context-mode belum terdeteksi. Buka sesi OpenCode baru lalu cek 'opencode plugin list'." >&2
  exit 1
fi

echo
echo "FULL SETUP SELESAI. Buka sesi OpenCode BARU, lalu coba:"
echo "  @ctx-doctor          -> cek instalasi context-mode"
echo "  @structured-workflow -> workflow tugas multi-langkah"
