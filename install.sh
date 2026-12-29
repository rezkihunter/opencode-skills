#!/usr/bin/env bash
# Pasang semua skill di folder skills/ repo ini ke OpenCode.
# Pakai: ./install.sh [--global|--project]
set -euo pipefail

MODE="global"
case "${1:-}" in
  ""|--global) MODE="global" ;;
  --project)   MODE="project" ;;
  -h|--help)
    echo "Pakai: ./install.sh [--global|--project]"
    echo "  (tanpa argumen / --global) pasang ke ~/.config/opencode/skills/"
    echo "  --project                   pasang ke .opencode/skills/ di folder saat ini"
    exit 0 ;;
  *)
    echo "Argumen tidak dikenal: $1 (coba --help)" >&2
    exit 1 ;;
esac

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$REPO_DIR/skills"

if [ "$MODE" = "project" ]; then
  DEST_DIR="$PWD/.opencode/skills"
else
  DEST_DIR="$HOME/.config/opencode/skills"
fi

if [ ! -d "$SRC_DIR" ]; then
  echo "Folder skills/ tidak ditemukan di $REPO_DIR" >&2
  exit 1
fi

mkdir -p "$DEST_DIR"
STAMP="$(date +%Y%m%d-%H%M%S)"
installed=""

for skill_dir in "$SRC_DIR"/*/; do
  [ -f "$skill_dir/SKILL.md" ] || continue
  name="$(basename "$skill_dir")"
  fm_name="$(sed -n 's/^name:[[:space:]]*//p' "$skill_dir/SKILL.md" | head -n 1 | tr -d '\r' | sed 's/[[:space:]]*$//')"
  if [ "$fm_name" != "$name" ]; then
    echo "ERROR: frontmatter $name/SKILL.md name='$fm_name' != nama folder '$name'. Perbaiki dulu, pemasangan dibatalkan." >&2
    exit 1
  fi
  if [ -e "$DEST_DIR/$name" ]; then
    # Backup di folder hidden .backups/ supaya tidak ikut terbaca sebagai skill.
    mkdir -p "$DEST_DIR/.backups"
    mv "$DEST_DIR/$name" "$DEST_DIR/.backups/$name.$STAMP"
    echo "Backup lama: $DEST_DIR/.backups/$name.$STAMP"
  fi
  cp -r "$skill_dir" "$DEST_DIR/$name"
  installed="$installed $name"
  echo "Terpasang: $DEST_DIR/$name/SKILL.md"
done

if [ -z "$installed" ]; then
  echo "Tidak ada skill (folder berisi SKILL.md) di $SRC_DIR" >&2
  exit 1
fi

echo "Selesai. Mulai sesi OpenCode BARU, lalu sebut skill-nya, misalnya: @structured-workflow"
