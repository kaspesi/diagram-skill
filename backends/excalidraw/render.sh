#!/usr/bin/env bash
# render.sh — Render an Excalidraw .excalidraw file to an image, fully locally.
# Usage: render.sh <input.excalidraw> [output.png]
#
# - No browser, no network, no Docker: uses @vraksha/excalidraw-cli (node-canvas).
# - Writes ONLY to the output path (defaults next to the input). Never to /tmp or $HOME.
# - The renderer is vendored once into the module's node_modules (inside DevHome).
#
# Env overrides:
#   EXCALI_FORMAT   png|jpeg|webp   (default png)
#   EXCALI_THEME    light|dark      (default light)
#   RENDER_BACKEND  vraksha         (default; hook point for a future chromium/svg backend)

set -euo pipefail

INPUT="${1:-}"
OUTPUT="${2:-}"

if [[ -z "$INPUT" ]]; then
  echo "Usage: render.sh <input.excalidraw> [output.png]" >&2
  exit 1
fi
if [[ ! -f "$INPUT" ]]; then
  echo "Error: file not found: $INPUT" >&2
  exit 1
fi

# Module root: prefer CLAUDE_SKILL_DIR (set by the dispatcher); else walk up from
# backends/excalidraw/ to the module root, where package.json + node_modules live.
SKILL_DIR="${CLAUDE_SKILL_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
FORMAT="${EXCALI_FORMAT:-png}"
THEME="${EXCALI_THEME:-light}"

if [[ -z "$OUTPUT" ]]; then
  OUTPUT="${INPUT%.*}.${FORMAT}"
fi
mkdir -p "$(dirname "$OUTPUT")"

# Resolve the renderer: prefer the vendored binary inside the module (under DevHome);
# install it there once if missing. Outputs never leave the project directory.
BIN="$SKILL_DIR/node_modules/.bin/excalidraw-cli"
if [[ ! -x "$BIN" && -f "$SKILL_DIR/package.json" ]] && command -v npm >/dev/null 2>&1; then
  echo "Vendoring renderer into ${SKILL_DIR}/node_modules (one-time)…" >&2
  ( cd "$SKILL_DIR" && npm install --silent --no-audit --no-fund )
fi

run_vraksha() {
  if [[ -x "$BIN" ]]; then
    "$BIN" "$INPUT" "$OUTPUT" -f "$FORMAT" -t "$THEME" -q
  elif command -v npx >/dev/null 2>&1; then
    echo "Vendored renderer unavailable — falling back to npx (caches under ~/.npm)…" >&2
    npx -y @vraksha/excalidraw-cli "$INPUT" "$OUTPUT" -f "$FORMAT" -t "$THEME" -q
  else
    echo "Error: no renderer available and npm/npx not found. Install Node.js first." >&2
    exit 1
  fi
}

case "${RENDER_BACKEND:-vraksha}" in
  vraksha) run_vraksha ;;
  *)
    echo "Error: unknown RENDER_BACKEND='${RENDER_BACKEND}'. Only 'vraksha' is implemented." >&2
    echo "       (SVG / Chromium backend is a documented future hook — see SKILL.md.)" >&2
    exit 1
    ;;
esac

echo "✓ Rendered: $OUTPUT"
