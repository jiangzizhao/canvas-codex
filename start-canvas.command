#!/usr/bin/env zsh
# Double-click to start the Excalidraw canvas server.
# 双击启动 Excalidraw 画布服务。保持这个窗口开着 = 画布一直在。
#
# Env overrides:
#   CANVAS_DIR  where mcp_excalidraw is cloned (default: $HOME/tools/mcp_excalidraw)
#   PORT        canvas port (default: 3000)
cd "$(dirname "$0")"
CANVAS_DIR="${CANVAS_DIR:-$HOME/tools/mcp_excalidraw}"
export PORT="${PORT:-3000}"
export ENABLE_CANVAS_SYNC=true

if [ ! -f "$CANVAS_DIR/dist/server.js" ]; then
  echo "✗ canvas server not found at: $CANVAS_DIR/dist/server.js"
  echo "  Run ./install.sh first (or set CANVAS_DIR to your mcp_excalidraw clone)."
  exit 1
fi

echo "▶ canvas running at http://127.0.0.1:$PORT  (close this window = stop the canvas)"
exec node "$CANVAS_DIR/dist/server.js"
