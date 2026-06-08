#!/usr/bin/env bash
# render.sh — DISPATCHER. Render a diagram source file to an image by routing on its
# extension to the matching backend under backends/.
# Usage: render.sh <input.(excalidraw|mmd)> [output] [extra backend flags...]
#
#   .excalidraw            → backends/excalidraw/render.sh   (PRIMARY)
#   .mmd / .mermaid        → backends/mermaid/render.sh      (LEGACY)

set -euo pipefail

INPUT="${1:-}"
if [[ -z "$INPUT" ]]; then
  echo "Usage: render.sh <input.excalidraw|.mmd> [output] [flags...]" >&2
  exit 1
fi
shift || true

if [[ ! -f "$INPUT" ]]; then
  echo "Error: file not found: $INPUT" >&2
  exit 1
fi

# Module root = the skill directory. Export it so backends can resolve the module-level
# node_modules (the Excalidraw renderer is vendored at the module root, not per-backend).
MODULE_DIR="${CLAUDE_SKILL_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
export CLAUDE_SKILL_DIR="$MODULE_DIR"

ext="${INPUT##*.}"
case "$ext" in
  excalidraw)
    exec bash "$MODULE_DIR/backends/excalidraw/render.sh" "$INPUT" "$@"
    ;;
  mmd|mermaid)
    exec bash "$MODULE_DIR/backends/mermaid/render.sh" "$INPUT" "$@"
    ;;
  *)
    echo "Error: no backend for extension '.$ext'." >&2
    echo "       Supported: .excalidraw (primary), .mmd / .mermaid (legacy)." >&2
    exit 1
    ;;
esac
