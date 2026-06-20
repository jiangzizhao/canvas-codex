#!/usr/bin/env bash
# Generate an image with your ChatGPT subscription and drop it onto the canvas.
# 用你的 ChatGPT 套餐生成一张图,并直接放到画布上。
#
# Usage:
#   gen.sh "a watercolor cat on a windowsill"
#   gen.sh "minimal logo" --size 1024x1024
#   gen.sh "make it night scene" --ref /path/to/source.png   # image-to-image / 图生图
#
# Env overrides:
#   IMAGEGEN     path to the chatgpt-imagegen executable (default: on PATH)
#   BACKEND      web | codex | auto   (default: web — uses ChatGPT web, no API key)
#   CANVAS_URL   canvas server URL    (default: http://127.0.0.1:3000)
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

IMAGEGEN="${IMAGEGEN:-chatgpt-imagegen}"
BACKEND="${BACKEND:-web}"
export CANVAS_URL="${CANVAS_URL:-http://127.0.0.1:3000}"

PROMPT="${1:-}"; shift || true
if [ -z "$PROMPT" ]; then
  echo "usage: gen.sh \"prompt\" [--size WxH] [--ref path]"
  exit 1
fi
SIZE="1024x1024"; REF=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --size) SIZE="$2"; shift 2;;
    --ref)  REF="$2";  shift 2;;
    *) shift;;
  esac
done

OUT="$(mktemp -t canvas-gen).png"
echo "▶ generating (backend=$BACKEND) …"
if [ -n "$REF" ]; then
  "$IMAGEGEN" "$PROMPT" --backend "$BACKEND" --size "$SIZE" -o "$OUT" -i "$REF"
else
  "$IMAGEGEN" "$PROMPT" --backend "$BACKEND" --size "$SIZE" -o "$OUT"
fi

echo "▶ placing on canvas …"
node "$HERE/add-image.mjs" "$OUT"
echo "✓ done → $CANVAS_URL"
