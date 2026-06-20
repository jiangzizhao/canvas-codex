#!/usr/bin/env bash
# One-shot installer: fetches & builds the three upstream pieces this project glues
# together, then symlinks the image-gen CLI onto your PATH.
#
# It installs into $TOOLS_DIR (default: $HOME/tools). Re-running is safe (idempotent).
#
# Upstreams (each MIT/Apache-2.0, installed from source, NOT bundled here):
#   - canvas:   https://github.com/yctimlin/mcp_excalidraw      (MIT)
#   - imagegen: https://github.com/leeguooooo/chatgpt-imagegen  (MIT)
#   - bridge:   https://github.com/leeguooooo/chrome-use        (Apache-2.0)
set -euo pipefail

TOOLS="${TOOLS_DIR:-$HOME/tools}"
mkdir -p "$TOOLS" "$HOME/.local/bin"
echo "==> installing into $TOOLS"

# --- 1. canvas (Excalidraw MCP server) -------------------------------------
if [ ! -d "$TOOLS/mcp_excalidraw" ]; then
  git clone --depth 1 https://github.com/yctimlin/mcp_excalidraw.git "$TOOLS/mcp_excalidraw"
fi
( cd "$TOOLS/mcp_excalidraw" && npm ci && npm run build )

# --- 2. image generation (ChatGPT subscription, no API key) ----------------
if [ ! -d "$TOOLS/chatgpt-imagegen" ]; then
  git clone --depth 1 https://github.com/leeguooooo/chatgpt-imagegen.git "$TOOLS/chatgpt-imagegen"
fi
ln -sf "$TOOLS/chatgpt-imagegen/chatgpt-imagegen" "$HOME/.local/bin/chatgpt-imagegen"

# --- 3. chrome-use (drives your real, logged-in Chrome) --------------------
echo "==> installing chrome-use binary (downloads a checksum-verified release)"
curl -fsSL https://raw.githubusercontent.com/leeguooooo/chrome-use/main/install.sh | sh
# extension source, for the offline 'Load unpacked' install (needed where the
# Chrome Web Store is blocked, e.g. mainland China):
if [ ! -d "$TOOLS/chrome-use-src" ]; then
  git clone --depth 1 https://github.com/leeguooooo/chrome-use.git "$TOOLS/chrome-use-src"
fi
"$HOME/.local/bin/chrome-use" extension install || true

cat <<'NEXT'

==> code is installed. Two manual steps remain (one-time):

  1. Load the chrome-use Chrome extension:
       Chrome Web Store (one click):
         https://chromewebstore.google.com/detail/chrome-use/knfcmbamhjmaonkfnjhldjedeobeafmk
       OR, where the Web Store is blocked (offline install):
         chrome://extensions  →  Developer mode ON  →  Load unpacked  →
         pick:  $HOME/tools/chrome-use-src/extensions/ab-connect
       (verify it shows name "chrome-use", developer "leeguooooo")

  2. Sign in to chatgpt.com in that same Chrome.

Then:
  ./start-canvas.command          # start the canvas (http://127.0.0.1:3000)
  ./bin/gen.sh "a watercolor cat" # generate + place on canvas

If ~/.local/bin is not on your PATH, add:  export PATH="$HOME/.local/bin:$PATH"
NEXT
