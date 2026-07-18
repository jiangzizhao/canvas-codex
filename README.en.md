<div align="right">English | <a href="./README.md">中文</a></div>

# canvas-codex — an infinite canvas + AI image loop

> Chat with your AI coding assistant; the images it generates **appear directly on an Excalidraw canvas** next to it. Drag, select, or scribble on the canvas, then ask it to **regenerate based on your edits**.
>
> Inspired by an X demo (Codex + an infinite canvas). This wires it up from **ready-made open-source bricks** — **no canvas to build, image generation runs on your existing ChatGPT plan (no API key, no per-image billing), and the assistant can be Claude Code or Codex.**

![demo](docs/cover-cash.png)

## 🖼️ Examples (all actually made with it)

The warm watercolor cover above was made like this: one prompt → image on the canvas → **draw arrow annotations on the canvas** ("turn the cash into USD / make the 钱 glyph bigger / remove that flower") → let it regenerate (image-to-image).

| Before | After (annotation-driven redraw) |
|:---:|:---:|
| ![before](docs/cover-cash-before.png) | ![after](docs/cover-cash.png) |

Same style, another one:

![infra](docs/cover-infra.png)

## How it works

No private protocol — **a local HTTP canvas acts as the mailbox**:

```
  you ──prompt──▶ AI assistant ──calls──▶ image gen (your ChatGPT plan)
                      │                            │
                      │                         PNG file
                      ▼                            ▼
            read back your edits ◀──── Excalidraw canvas (http://127.0.0.1:3000)
                      ▲                            ▲
                      └──── you drag / select / scribble on it ───┘
```

- **Canvas** = [Excalidraw MCP server](https://github.com/yctimlin/mcp_excalidraw): a local web canvas + REST/WebSocket API.
- **Image gen** = [chatgpt-imagegen](https://github.com/leeguooooo/chatgpt-imagegen): generates via your logged-in ChatGPT web session — **uses your subscription, no API key** (also supports Codex / OpenAI API backends).
- **Bridge** = [chrome-use](https://github.com/leeguooooo/chrome-use): lets the CLI drive your **real, logged-in** Chrome (needed to pass Cloudflare and use the web subscription).
- **Glue** = the two small scripts in this repo: `bin/gen.sh` (generate + place) and `bin/add-image.mjs` (place any local image).

## ✨ Features

- 🆓 **Image gen on your existing ChatGPT plan** — free/Go/Plus all work, no OpenAI API key, no per-image billing
- 🖼️ **Canvas is just Excalidraw** — nothing custom, no source changes
- 🤖 **Assistant-agnostic** — Claude Code, Codex CLI, Cursor all work
- 🔁 **Image-to-image / edit loop** — edit on canvas, regenerate using the original as reference
- 🧩 **All three upstreams are open source** (MIT / Apache-2.0); this repo is glue only, it does not re-bundle their code

## 📦 Prerequisites

- **Node.js** ≥ 18, **Python** ≥ 3.10
- **Google Chrome**
- A **ChatGPT account** (free works, with a daily image cap; paid = higher limits)
- An **AI coding assistant** (optional but it's the fun part): Claude Code or Codex CLI

## 🚀 Install

### Option A: one-shot script (recommended)

```bash
git clone https://github.com/<you>/canvas-codex.git
cd canvas-codex
./install.sh
```

`install.sh` clones the three upstreams into `~/tools/`, builds the canvas, and symlinks the image-gen CLI into `~/.local/bin`. It then prints the two remaining manual steps below.

### Option B: manual

```bash
TOOLS="$HOME/tools"; mkdir -p "$TOOLS" "$HOME/.local/bin"

# 1) canvas
git clone https://github.com/yctimlin/mcp_excalidraw.git "$TOOLS/mcp_excalidraw"
cd "$TOOLS/mcp_excalidraw" && npm ci && npm run build && cd -

# 2) image-gen CLI
git clone https://github.com/leeguooooo/chatgpt-imagegen.git "$TOOLS/chatgpt-imagegen"
ln -sf "$TOOLS/chatgpt-imagegen/chatgpt-imagegen" "$HOME/.local/bin/chatgpt-imagegen"

# 3) chrome-use (checksum-verified binary) + extension source
curl -fsSL https://raw.githubusercontent.com/leeguooooo/chrome-use/main/install.sh | sh
git clone --depth 1 https://github.com/leeguooooo/chrome-use.git "$TOOLS/chrome-use-src"
chrome-use extension install
```

### Install the Chrome extension (one-time)

To let the CLI drive your Chrome, install the chrome-use extension:

- **If you can reach the Chrome Web Store** — open this and click *Add to Chrome*:
  <https://chromewebstore.google.com/detail/chrome-use/knfcmbamhjmaonkfnjhldjedeobeafmk>
  (verify: name **chrome-use**, developer **leeguooooo** — don't install random search results)

- **If the Web Store is blocked (e.g. mainland China) → Load unpacked**:
  1. open `chrome://extensions`
  2. turn on **Developer mode** (top right)
  3. click **Load unpacked** (top left)
  4. pick the folder `~/tools/chrome-use-src/extensions/ab-connect`
  5. "chrome-use" appears in the list (if Chrome asks to disable developer-mode extensions on restart, keep it)

### Sign in to chatgpt.com

In that **same Chrome**, sign in to `chatgpt.com` (images are generated under whatever account is logged in).

## ▶️ Usage

**1. Start the canvas** (double-click `start-canvas.command`, or):

```bash
./start-canvas.command          # keep the window open = canvas stays up
```

Open **http://127.0.0.1:3000** in your browser, on the right half of the screen.

**2. Generate (CLI):**

```bash
./bin/gen.sh "a watercolor cat on a windowsill"
./bin/gen.sh "minimal logo" --size 1024x1024
./bin/gen.sh "make it a neon night scene" --ref /path/to/source.png   # image-to-image

# place any local image onto the canvas
node bin/add-image.mjs /path/to/image.png
```

**3. With an AI coding assistant (the real point):**

Register the canvas MCP so the assistant can read the canvas, place images, and regenerate from your edits:

```bash
# Claude Code
claude mcp add excalidraw --scope user \
  -e EXPRESS_SERVER_URL=http://127.0.0.1:3000 -e ENABLE_CANVAS_SYNC=true \
  -- node "$HOME/tools/mcp_excalidraw/dist/index.js"

# Codex CLI
codex mcp add excalidraw \
  --env EXPRESS_SERVER_URL=http://127.0.0.1:3000 \
  -- node "$HOME/tools/mcp_excalidraw/dist/index.js"
```

Then just say: "draw a cat" → it runs `gen.sh`, places the image; box a region on the canvas, add an arrow note, say "redraw what I boxed" → it reads the canvas back and regenerates using the original as reference.

## 🔧 Choosing an image backend

`chatgpt-imagegen` has three sources, switchable via `BACKEND=` or `--backend`:

| Backend | Cost | Needs | Best for |
|---|---|---|---|
| `web` (default) | spends your **ChatGPT web chat** quota, **no per-image charge** | logged-in Chrome + chrome-use extension | personal use on a subscription |
| `codex` | spends your **Codex usage** quota | `codex login` (ChatGPT Plus+) | you already pay for Codex |
| OpenAI API | **per image** (a few cents) | `OPENAI_API_KEY` | reliability, batch, no ToS worries |

> Want maximum reliability, no browser fiddling, no ToS gray area? Use the official OpenAI API (a few dollars/month at low volume).

## ⚠️ Notes

- Canvas elements live **in memory**; restarting the canvas clears them — export from Excalidraw first if you want to keep something.
- The `web` backend is **browser automation**, more fragile than an API; while generating, Chrome shows a "chrome-use started debugging this browser" banner — **that's normal, don't click stop**.
- Free/Go plans have a **daily image cap**; if you hit it, wait a day or switch to the API.

## 🔗 Related

- [ref-mg-video-skill](https://github.com/jiangzizhao/ref-mg-video-skill) — a reference-driven **MG animation video** skill (Claude Code / Codex). It uses canvas-codex's `chatgpt-imagegen` as its image backend: one reference image locks the style → generate a consistent illustration set → cut out transparent elements → compose stop-motion animation in Remotion → render mp4. **Lock style → generate → then animate.**

## 📜 Disclaimer

The `web` backend uses your ChatGPT web subscription via browser automation, which is a **gray area under OpenAI's Terms of Service**. This project is for **personal, local use only** — don't run it as a public service or abuse it at scale; account risk is your own. For a compliant, stable setup, use the official OpenAI API.

## 🙏 Credits

This project just glues together the following great open-source work — all credit to the original authors:

- [yctimlin/mcp_excalidraw](https://github.com/yctimlin/mcp_excalidraw) — Excalidraw canvas MCP (MIT)
- [leeguooooo/chatgpt-imagegen](https://github.com/leeguooooo/chatgpt-imagegen) — image gen via ChatGPT subscription (MIT)
- [leeguooooo/chrome-use](https://github.com/leeguooooo/chrome-use) — drive a real Chrome (Apache-2.0)
- [Excalidraw](https://github.com/excalidraw/excalidraw) — the canvas itself (MIT)

## 📄 License

[MIT](./LICENSE) © 2026
