<div align="right"><a href="./README.en.md">English</a> | 中文</div>

# canvas-codex —— 无限画布 + AI 生图回环

> 跟你的 AI 编程助手聊天,它生成的图片**直接出现在右边的 Excalidraw 画布上**;你在画布上拖动、框选、涂改,再让它**按你的修改重画**。
>
> 灵感来自一条 X 上的演示(Codex + 无限画布)。这里把它拆成**几块现成的开源积木**拼起来——**画布不用自己写,生图走你已有的 ChatGPT 套餐(不用 API key、不按张烧钱),AI 助手用 Claude Code 或 Codex 都行。**

![demo](docs/cover-cash.png)

## 🖼️ 示例(都是用它真做出来的)

上面这张暖色水彩封面,流程就是:跟 AI 说一句话出图 → **在画布上画箭头批注**("手里换成美元 / 「钱」字放大 / 去掉那朵花")→ 让它图生图重画。

| 改之前 | 批注重画之后 |
|:---:|:---:|
| ![before](docs/cover-cash-before.png) | ![after](docs/cover-cash.png) |

同一套风格再来一张:

![infra](docs/cover-infra.png)

## 它怎么工作

没有任何私有协议——**用一个本地 HTTP 画布当"信箱"**:

```
  你 ──一句话──▶ AI 助手 ──调用──▶ 生图(你的 ChatGPT 套餐)
                    │                         │
                    │                     PNG 图片
                    ▼                         ▼
              读回你的修改 ◀──── Excalidraw 画布 (http://127.0.0.1:3000)
                    ▲                         ▲
                    └──── 你在画布上拖动/框选/涂改 ───┘
```

- **画布** = [Excalidraw MCP server](https://github.com/yctimlin/mcp_excalidraw),本地跑一个网页画布 + REST/WebSocket 接口。
- **生图** = [chatgpt-imagegen](https://github.com/leeguooooo/chatgpt-imagegen):驱动你登录的 ChatGPT 网页出图,**吃订阅额度,不用 API key**(也支持 Codex / OpenAI API 两种后端)。
- **桥** = [chrome-use](https://github.com/leeguooooo/chrome-use):让命令行能操作你**真实的、已登录的** Chrome(这样才能过 Cloudflare 验证、用你的网页订阅生图)。
- **胶水** = 本仓库的两个小脚本:`bin/gen.sh`(生图 + 放上画布)和 `bin/add-image.mjs`(把任意本地图片放上画布)。

## ✨ 特点

- 🆓 **生图用你已有的 ChatGPT 套餐**,免费/Go/Plus 都行,不用 OpenAI API key、不按张计费
- 🖼️ **画布是现成的 Excalidraw**,零自研、零改源码
- 🤖 **AI 助手无关**:Claude Code、Codex CLI、Cursor 都能驱动
- 🔁 **图生图 / 编辑回环**:画布上改完,拿原图当参考重画
- 🧩 **三块上游全开源**(MIT / Apache-2.0),本仓库只放胶水,不重打包别人代码

## 📦 前置

- **Node.js** ≥ 18、**Python** ≥ 3.10
- **Google Chrome**
- 一个 **ChatGPT 账号**(免费亦可,有每日生图上限;付费额度更高)
- 一个 **AI 编程助手**(可选,但这是它好玩的地方):Claude Code 或 Codex CLI

## 🚀 安装

### 方式 A：一键脚本(推荐)

```bash
git clone https://github.com/<你的用户名>/canvas-codex.git
cd canvas-codex
./install.sh
```

`install.sh` 会把三块上游 clone 到 `~/tools/` 并编译好画布、把生图 CLI 软链到 `~/.local/bin`。装完它会打印剩下两步手动操作(见下)。

### 方式 B：手动分步

```bash
TOOLS="$HOME/tools"; mkdir -p "$TOOLS" "$HOME/.local/bin"

# 1) 画布
git clone https://github.com/yctimlin/mcp_excalidraw.git "$TOOLS/mcp_excalidraw"
cd "$TOOLS/mcp_excalidraw" && npm ci && npm run build && cd -

# 2) 生图 CLI
git clone https://github.com/leeguooooo/chatgpt-imagegen.git "$TOOLS/chatgpt-imagegen"
ln -sf "$TOOLS/chatgpt-imagegen/chatgpt-imagegen" "$HOME/.local/bin/chatgpt-imagegen"

# 3) chrome-use(下载校验过 sha256 的二进制)+ 扩展源码
curl -fsSL https://raw.githubusercontent.com/leeguooooo/chrome-use/main/install.sh | sh
git clone --depth 1 https://github.com/leeguooooo/chrome-use.git "$TOOLS/chrome-use-src"
chrome-use extension install
```

### 装 Chrome 扩展(一次性)

让命令行能驱动你的 Chrome,需要装 chrome-use 扩展:

- **能上 Chrome 应用商店**:打开下面这个链接,点 *Add to Chrome*
  <https://chromewebstore.google.com/detail/chrome-use/knfcmbamhjmaonkfnjhldjedeobeafmk>
  (核对:名称 **chrome-use**、开发者 **leeguooooo**,**别从搜索框搜着装,谨防山寨**)

- **上不了商店(如国内)→ 离线"加载已解压扩展"**:
  1. Chrome 地址栏打开 `chrome://extensions`
  2. 右上角打开 **开发者模式 / Developer mode**
  3. 左上角点 **加载已解压的扩展程序 / Load unpacked**
  4. 选这个文件夹:`~/tools/chrome-use-src/extensions/ab-connect`
  5. 列表里出现 **chrome-use** 即成功(重启 Chrome 若问"是否停用开发者模式扩展",选保留)

### 登录 chatgpt.com

在**同一个 Chrome** 里登录 `chatgpt.com`(用哪个账号,就用哪个账号的额度生图)。

## ▶️ 使用

**1. 启动画布**(双击 `start-canvas.command`,或):

```bash
./start-canvas.command          # 保持窗口开着 = 画布一直在
```

浏览器打开 **http://127.0.0.1:3000**,摆到屏幕右半边。

**2. 生图(命令行)**:

```bash
./bin/gen.sh "一只水彩画的猫坐在窗台上"
./bin/gen.sh "极简风格 logo" --size 1024x1024
./bin/gen.sh "把它改成夜景霓虹风" --ref /路径/原图.png   # 图生图

# 单独把一张本地图片放上画布
node bin/add-image.mjs /路径/图片.png
```

**3. 配合 AI 编程助手(灵魂玩法)**：

把画布的 MCP 注册给你的助手,它就能**自己读画布、放图、按你的修改重画**:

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

然后直接对它说:「画一只猫」→ 它跑 `gen.sh` 出图、放上画布;你在画布上框个区域、加个箭头说明,再说「按我框的重画」→ 它读回画布、拿原图当参考重画。

## 🔧 生图后端怎么选

`chatgpt-imagegen` 有三种来源,用 `BACKEND=` 或 `--backend` 切换:

| 后端 | 花费 | 需要 | 适合 |
|---|---|---|---|
| `web`（默认） | 吃 **ChatGPT 网页对话**额度,**不按张计费** | 登录的 Chrome + chrome-use 扩展 | 个人、想白嫖订阅额度 |
| `codex` | 吃 **Codex 用量**额度 | `codex login`(ChatGPT Plus+) | 已有 Codex 订阅 |
| OpenAI API | **按张计费**(几分/张) | `OPENAI_API_KEY` | 要稳定、批量、无 ToS 顾虑 |

> 想最稳、不折腾浏览器、不担心 ToS:用 OpenAI 官方 API(量小一个月也就几块钱)。

## ⚠️ 注意事项

- 画布元素**存在内存里**,重启画布会清空——要留的先在 Excalidraw 里导出。
- `web` 后端是**浏览器自动化**,比 API 脆;生图时 Chrome 会弹"chrome-use 已开始调试此浏览器"横幅,**正常,别点停止**。
- 免费/Go 套餐**每日生图有上限**,撞到了等次日或临时改用 API。

## 🔗 相关项目

- [ref-mg-video-skill](https://github.com/jiangzizhao/ref-mg-video-skill) —— 参考图驱动的 **MG 动画视频** skill（Claude Code / Codex）。它把 canvas-codex 里的 `chatgpt-imagegen` 当生图后端:一张参考图定风格 → 出一套风格统一的插画 → 抠透明元素 → Remotion 合成定格动画渲成 mp4。**先定风格 → 出图 → 再动画。**

## 📜 免责声明

`web` 后端通过浏览器自动化使用你的 ChatGPT 网页订阅,属于 **OpenAI 服务条款的灰色地带**。本项目仅供**个人本地学习/自用**,请勿用于对外服务或大规模滥用;由此产生的账号风险自负。需要合规稳定的方案请改用 OpenAI 官方 API。

## 🙏 致谢

本项目只是把下面这些优秀的开源工作拼在一起,全部荣誉归原作者:

- [yctimlin/mcp_excalidraw](https://github.com/yctimlin/mcp_excalidraw) — Excalidraw 画布 MCP(MIT)
- [leeguooooo/chatgpt-imagegen](https://github.com/leeguooooo/chatgpt-imagegen) — 用 ChatGPT 订阅生图(MIT)
- [leeguooooo/chrome-use](https://github.com/leeguooooo/chrome-use) — 驱动真实 Chrome(Apache-2.0)
- [Excalidraw](https://github.com/excalidraw/excalidraw) — 画布本体(MIT)

## 📄 License

[MIT](./LICENSE) © 2026
