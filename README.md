# Multi-Platform Downloader · 多平台视频下载器 Telegram Bot

A Telegram bot that downloads videos from Douyin, X/Twitter, Xiaohongshu/rednote, YouTube, Bilibili and more: send a link, get the video back with its title or original text. Optionally, it can also transcribe speech locally with Whisper and summarise it with Ollama. Runs entirely on your Mac: free, nothing leaves your machine.

一个运行在本地 Mac 上的 Telegram 多平台视频下载 Bot：发一条链接，回你视频（附标题/原文）。支持抖音、X(Twitter)、小红书/rednote、YouTube、B站等平台。可选开启本地 Whisper 转文案 + Ollama 梳理，数据不上云。

---

> **部署到 VPS / 不要转录**：`.env` 里 `ENABLE_TRANSCRIBE=0`，不装 Whisper/Ollama 也能跑（截图 `ENABLE_SCREENSHOT` 默认开，install.sh 会装 Chromium；填 0 则连 Playwright 也不用装）。一键 systemd 部署看 [`vps/README.md`](vps/README.md)。

## ✨ 功能

- 📥 **视频获取** — 抖音无需登录，其他平台需配置 cookie
- 🎙️ **本地语音转文案（可选）** — 使用 Whisper，完全离线，中文识别准确
- 🤖 **AI 文案梳理（可选）** — 使用本地 Ollama + qwen2.5:7b，超过800字自动梳理
- 🔗 **链接去追踪** — 抖音短链自动解析成干净的数字 ID 链接
- 📝 **X 推文提取** — 自动提取推文原文，不转文案
- 🖼️ **图文识别** — 自动识别抖音图文笔记并提示
- 🔒 **白名单保护** — 只响应指定用户和群组

---

## 📤 输出格式

**抖音/其他平台：**

```
[视频文件]

视频标题：xxx

文案：
[Whisper 识别的完整文案]

原视频链接：https://www.douyin.com/video/xxx
```

**文案超过800字时额外输出：**

```
视频标题：xxx

梳理后的文案：
[AI 梳理内容]

原视频链接：https://...
```

**X/Twitter：**

```
[视频文件]

📝 推文内容：
[推文原文]

🔗：https://x.com/...
```

---

## 📋 系统要求

- macOS（Apple Silicon 推荐，M1/M2/M3/M4）；或 Linux（Ubuntu / Debian，一键部署见 [`vps/README.md`](vps/README.md)）
- Python 3.11（项目按 3.11 开发和测试，**不建议用更新的版本**，部分依赖可能装不上）
- 开启转文案：16GB 内存以上；关闭转文案（`ENABLE_TRANSCRIBE=0`）：无特别要求

---

## 🚀 安装步骤（请按顺序做）

> ⚠️ **两个容易踩的坑**
> 1. 下面所有命令都在**项目根目录**（`~/multi-platform-downloader`，里面能看到 `bot.py` 和 `.env`）里运行。只 clone 一次，不要在 clone 出来的文件夹里再 clone，否则会出现 `multi-platform-downloader/multi-platform-downloader/...` 嵌套，找不到 `.env`。
> 2. 复制命令时，**不要把行尾的 `# 注释` 一起粘进终端**。macOS 的 zsh 默认不把 `#` 当注释，会报 `chmod: #: No such file or directory`。

### 第 0 步：自查环境

```bash
python3 --version      # 看当前 Python 版本（仅供参考，后面会装 3.11）
brew --version         # 看有没有 Homebrew
xcode-select -p        # 应显示 /Library/Developer/CommandLineTools
```

**需要：Homebrew + Xcode 命令行工具。**

- 没有 Homebrew：到 <https://brew.sh> 复制官方安装命令运行。
- `xcode-select -p` 报错，或后面 `brew install` 提示 `the bottle needs the Xcode Command Line Tools`：

  ```bash
  xcode-select --install
  ```

  会弹出窗口，点"安装"，等几分钟到十几分钟。只装了 Xcode.app **不够**。如果没弹窗，或提示已装但 brew 仍报错，先重置再装：

  ```bash
  sudo rm -rf /Library/Developer/CommandLineTools
  xcode-select --install
  ```

  装完再运行 `xcode-select -p` 确认。

### 第 1 步：下载代码

```bash
git clone https://github.com/oli59er3/multi-platform-downloader.git
cd multi-platform-downloader
pwd
```

`pwd` 应该只显示 `.../multi-platform-downloader` 一层。

### 第 2 步：安装基础工具

```bash
brew install python@3.11 ffmpeg
ls /opt/homebrew/bin/python3.11
```

最后一行能显示路径就对了。`ffmpeg` 用于音视频处理，Whisper 读音频也需要它。

### 第 3 步：创建虚拟环境并安装依赖

Homebrew 的 Python 不允许直接往系统里装包（会报 `externally-managed-environment`），必须用虚拟环境。**目录名必须是 `.venv`（前面有点）**，`run.sh` 靠这个名字识别。不要用 `--break-system-packages`，可能弄坏 Homebrew 的 Python。

```bash
cd ~/multi-platform-downloader
/opt/homebrew/bin/python3.11 -m venv .venv
.venv/bin/python -m pip install requests pillow "python-telegram-bot[job-queue]" yt-dlp playwright kurigram tgcrypto
.venv/bin/python -m playwright install chromium
```

说明：

- `"python-telegram-bot[job-queue]"` 的引号不能省（zsh 会把方括号当通配符），不带 `[job-queue]` 启动时会报 `'NoneType' object has no attribute 'run_repeating'`。
- `playwright install chromium` 会下载一百多 MB 的浏览器，截图、腾讯新闻视频、小红书兜底都要用它。
- 大文件发送（>50MB）用的是 `kurigram`，导入名和 `pyrogram` 一样，代码不用改。官方 `pyrogram` 已停更，新建的群里发大文件会报 `Peer id invalid`。如果你已经装了 `pyrogram` 且没遇到这个报错，可以先不换。
- 以后缺什么包，都用同样的方式装进虚拟环境：`.venv/bin/python -m pip install 包名`。

### 第 4 步：转文案（可选）

`.env` 里的 `ENABLE_TRANSCRIBE` 控制是否转文案：

| 设置 | 行为 | 需要装什么 |
| --- | --- | --- |
| `ENABLE_TRANSCRIBE=0` | **关闭**：不跑 Whisper 转文案，也不调 Ollama 梳理，只发 视频 + 标题/原文 + 链接 | 什么都不用装 |
| 不写，或 `1`（默认） | **开启**（原来的完整功能）：抖音视频下载后用本地 Whisper 转文字，超过 800 字再用 Ollama 梳理 | Whisper + Ollama（见下） |

只想先跑通 Bot 的，建议先填 `0`，以后再开。

开启转文案时：

```bash
cd ~/multi-platform-downloader
.venv/bin/python -m pip install openai-whisper
brew install ollama
brew services start ollama
ollama pull qwen2.5:7b
```

- 没装 Whisper 会报 `FileNotFoundError: ... 'whisper'`。
- Whisper 首次运行会自动下载模型约 150MB，第一次会比较慢，不是卡死。
- 10 分钟视频处理约需 15-20 分钟。
- 默认只有**抖音**会转文案，其他平台只发 视频 + 标题/原文 + 链接，消息里加 `/text` 口令可强制转录。

### 第 5 步：配置 Telegram Bot

1. 找 **@BotFather** 创建 bot，保存 Token
2. `/setprivacy` → 选 bot → `Disable` — 禁用隐私模式，让 bot 可以读取群里所有消息
3. 确认群组功能已开启（Groups enabled），这样才能把 bot 加入群组
4. **想在群里使用：把 Bot 拉进群，并给 Bot 管理员权限**，否则它在群里发不了消息

> **说明：** Privacy mode 设为 Disabled 后，bot 拥有全量读取权限，可以抓取聊天窗口中所有文本，不需要被 @ 才能响应。

### 第 6 步：配置 Cookie（按需）

**抖音：** 无需 cookie。

**X/Twitter：** 需要登录 cookie，两个值：`auth_token` 和 `ct0`。获取方法：

1. 在浏览器里打开并登录 <https://x.com>，按 `F12`（Mac 为 `Cmd + Option + I`）打开开发者工具
2. 顶部点 **Application（应用）**；窗口较窄看不到时，点右上角 `>>` 展开更多标签
3. 左侧展开 **Storage（存储）→ Cookies**，点 `https://x.com`
4. 在右侧列表中找到这两项，双击 Value（值）复制：
   - `auth_token`：核心登录身份令牌
   - `ct0`：CSRF 校验令牌（接口调用通常要同时带上这两个）
5. 把两个值替换进下面命令里的"你的 auth_token"和"你的 ct0"，生成 cookie 文件：

```bash
printf '# Netscape HTTP Cookie File\n.x.com\tTRUE\t/\tTRUE\t2147483647\tauth_token\t你的auth_token\n.x.com\tTRUE\t/\tTRUE\t2147483647\tct0\t你的ct0\n' > ~/x-cookies.txt
```

> 🔒 **安全提醒**：这两个值等同于你的 X 登录凭据。cookie 文件放在用户主目录（`~/x-cookies.txt`），**不要放进仓库、不要提交到 GitHub、不要发给别人**。`.env` 里的 `X_COOKIES` 填的是**文件路径**（留空则用默认的 `~/x-cookies.txt`），不是 token 本身。

**小红书 / rednote：** 正常不需要 cookie。裸请求会被甩到登录页，bot 会自动换无头 Chromium 加载（游客 cookie 由页面 JS 生成），所以第 3 步的 `playwright install chromium` 不能省。`XHS_COOKIES`（默认 `~/xhs-cookies.txt`，Netscape 格式）是可选项，只给仅登录可见的内容用。

> 小红书风控较严，**不要在短时间内频繁、连续地发链接下载**，容易触发登录墙或限制访问。

### 第 7 步：配置 `.env`

```bash
cd ~/multi-platform-downloader
cp .env.example .env
```

用编辑器打开 `.env`，填入：

```
BOT_TOKEN        — 从 @BotFather 拿到的 token
ALLOWED_USER     — 允许私聊的用户 ID（多个用英文逗号分隔）
ALLOWED_GROUP    — 允许响应的群 ID（多个用英文逗号分隔）
BADNEWS_COOKIES  — 可选，巴比馒头官网 Cookie
TELEGRAM_API_ID  — 可选，my.telegram.org 申请；填了才支持发 >50MB 大文件（最高 2GB）
TELEGRAM_API_HASH— 可选，同上，与 API_ID 成对填写
ENABLE_TRANSCRIBE — 可选，填 0 关掉 Whisper 转文案 + Ollama 梳理
ENABLE_SCREENSHOT — 可选，填 0 关掉 Playwright 截图（不装浏览器时）
SAVE_DIR / X_COOKIES / DOUYIN_COOKIES / XHS_COOKIES — 可选，改默认路径（填文件路径）
```

> 🔒 `.env` 里有 Bot Token，**不要提交到 GitHub**（确认 `.gitignore` 里有 `.env`）。

### 第 8 步：启动

```bash
cd ~/multi-platform-downloader
chmod +x run.sh
./run.sh
```

`run.sh` 做了什么：检查 `.env` 是否存在 → 加载 `.env` → 把 `.venv/bin` 加入 `PATH`（这样才找得到 `whisper`、`yt-dlp` 命令）→ 优先用 `.venv` 里的 Python 运行 `bot.py`。

看到下面这两行，并且终端停在那里没有报错，就是启动成功了：

```
✅ Bot 启动中...
✅ Pyrogram（大文件发送）已连接
```

这时去 Telegram 给 Bot 发一个视频链接试试。

**停止和重启：**

- 在运行的终端按 `Ctrl+C` 停止。
- 同一个 Bot Token 同一时间只能有一个程序在运行。重启前先确认旧的已停掉：

  ```bash
  pkill -f bot.py
  sleep 2
  ps aux | grep "[b]ot.py"
  ```

  最后一行没有输出就说明都停掉了。否则会报 `database is locked`（Pyrogram 会话被占用）或 Telegram 的 `Conflict: terminated by other getUpdates request`。

**可以忽略的提示：** `[pkb] 归档模块未加载，本次不落盘: No module named 'telegram_archive'` — 这是可选的归档功能，不影响 Bot 工作。

---

## ⚡ 快速启动（已按上面装好环境的，日常使用）

```bash
cd ~/multi-platform-downloader
./run.sh
```

首次部署的 5 行版本（前提：已完成第 0-3 步）：

```bash
git clone https://github.com/oli59er3/multi-platform-downloader.git
cd multi-platform-downloader
cp .env.example .env
chmod +x run.sh
./run.sh
```

填完 `.env`（至少 `BOT_TOKEN`、`ALLOWED_USER`）再运行最后一行。

---

## 🧯 常见问题

| 现象 | 原因 / 处理 |
| --- | --- |
| `./run.sh: ... python3.11: No such file or directory` / `❌ 找不到 Python` | 没有 `.venv`。Mac 按第 2、3 步装；Linux 运行 `sudo bash vps/install.sh` |
| `error: externally-managed-environment` | 不能直接 pip 装到 Homebrew 的 Python。按第 3 步用虚拟环境 `.venv` |
| `brew install` 报 `the bottle needs the Xcode Command Line Tools` | 按第 0 步装命令行工具 |
| `ModuleNotFoundError: No module named 'xxx'` | 缺依赖：`.venv/bin/python -m pip install xxx` |
| `'NoneType' object has no attribute 'run_repeating'` | 装 `"python-telegram-bot[job-queue]"`（带引号） |
| `FileNotFoundError: ... 'whisper'` | 没装 Whisper，或没用 `run.sh` 启动（`PATH` 里没有 `.venv/bin`）。装 `openai-whisper`，或 `.env` 里设 `ENABLE_TRANSCRIBE=0` |
| `sqlite3.OperationalError: database is locked` | 有另一个 Bot 在运行：`pkill -f bot.py` 后重启 |
| `❌ 缺少 .env 文件`，但你明明看到有 | 你不在项目根目录。`pwd` 看一下，`cd ~/multi-platform-downloader` 再运行 |
| `chmod: #: No such file or directory` | 把行尾 `# 注释` 也粘进终端了，可以忽略，`run.sh` 其实已经有执行权限 |
| 发小红书链接，Bot 回的是登录页内容 / "拿不到这条笔记" | ① 确认是最新代码（2026-11-30 起支持 `xhslink.cn` 短链）② 确认装了 Playwright 和 Chromium ③ 不要短时间内频繁请求 ④ 也可以用浏览器打开短链，把跳转后的完整地址发给 Bot |
| 往新建的群发大文件报 `Peer id invalid` | 把 `pyrogram` 换成 `kurigram`：`pip uninstall -y pyrogram && pip install kurigram tgcrypto` |
| Bot 在群里不回复 / 发不出消息 | 确认已把 Bot 设为群管理员、`/setprivacy` 已设为 Disable、群 ID 已写进 `ALLOWED_GROUP` |

遇到新报错：把终端里从 `Traceback` 开始的完整内容复制下来排查。贴到公开的地方之前，记得把 Token、cookie 的值打码。

---

### 🌏 国内用户额外说明

Telegram 在中国大陆被封锁，Bot 需要连接 `api.telegram.org`，**必须配置代理才能正常运行**。

---

## 📱 支持平台

| 平台               | 视频                                | 文案      | 需要 Cookie            |
| ---------------- | --------------------------------- | ------- | -------------------- |
| 抖音               | ✅                                 | ✅       | ❌ 无需登录               |
| TikTok           | ✅                                 | ✅       | ❌                    |
| X/Twitter        | ✅                                 | ✅ 推文原文  | ✅ 需要                 |
| YouTube          | ✅                                 | ✅       | ❌                    |
| B站               | ✅                                 | ✅       | ❌                    |
| Instagram        | ✅                                 | ✅       | ✅ 需要                 |
| 微博               | ✅                                 | ✅       | ❌                    |
| 快手               | ✅                                 | ✅       | ❌                    |
| 小红书 / rednote 视频 | ✅ 分享页直链（含 `xhslink.cn` 短链）            | ✅ 标题+正文 | ❌ 无需（裸请求撞墙时自动用无头浏览器） |
| 小红书 / rednote 图文 | ✅ 相册                              | ✅ 标题+正文 | ❌ 无需                 |
| 微信视频号            | ✅ 第三方上游（snapany API / anyfetcher） | ✅ 标题    | 可选 `SNAPANY_API_KEY` |

---

## ⚠️ 注意事项

- 视频不自动删除，需手动清理 `~/Downloads/抖音/`
- 文案超过800字自动触发 AI 梳理
- 抖音无需登录可以直接下载视频、提取文案
- Instagram、X 等平台需要配置 cookie 才能下载；小红书正常不需要（见第 6 步）
- 小红书请勿短时间内频繁下载，避免触发风控
- 视频超过 50MB：配了 `TELEGRAM_API_ID`/`HASH` 则走 Pyrogram 直发原画（上限 2GB），超 2GB 提示本地路径手动提取；未配则自动压缩发送（上限 200MB），超 200MB 提示手动提取
- 图文内容需要 cookie 才能自动提取，未配置时请手动保存图片
- Whisper 首次运行会下载模型约 150MB
- 10分钟视频处理约需 15-20 分钟，请耐心等待
- Bot 需保持 Mac 开机且终端运行
- Telegram 保留24小时内未读消息，重启后会自动补处理

---

## ⚙️ 开机自启

### Linux（systemd）

`sudo bash vps/install.sh` 会装好 `.venv` 和依赖，并注册 `douyin-bot` 服务（详见 [`vps/README.md`](vps/README.md)）。服务在后台常驻，不会自己"结束"：

| 操作 | 命令 |
| --- | --- |
| 启动 / 重启 / 停止 | `sudo systemctl start douyin-bot` / `restart` / `stop`（成功时没有任何输出，这是正常的） |
| 看是否在运行 | `systemctl status douyin-bot`，`Active: active (running)` 就是在跑 |
| 实时看日志 | `journalctl -u douyin-bot -f`（`Ctrl+C` 只退出日志，不会停 Bot） |
| 开机自启 | `sudo systemctl enable douyin-bot` |
| 更新代码 | `cd /opt/douyin-bot && git pull && sudo systemctl restart douyin-bot` |

服务在跑时不要再手动 `./run.sh`，同一个 Token 只能有一个程序在线。

### macOS（launchd）

用 `run.sh` 启动，这样会自动加载 `.env`、使用 `.venv` 里的依赖，并把 `.venv/bin` 加进 `PATH`：

```bash
cat > ~/Library/LaunchAgents/com.douyin.bot.plist << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.douyin.bot</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>/Users/你的用户名/multi-platform-downloader/run.sh</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
    <key>StandardOutPath</key>
    <string>/tmp/douyin-bot.log</string>
    <key>StandardErrorPath</key>
    <string>/tmp/douyin-bot-error.log</string>
</dict>
</plist>
EOF

launchctl load ~/Library/LaunchAgents/com.douyin.bot.plist
```

> 记得把 `/Users/你的用户名/multi-platform-downloader/run.sh` 改成你实际的路径。启动前先 `Ctrl+C` 停掉手动运行的 Bot，避免两个同时跑。

---

## 📜 更新日志

### 2026-11-30

- 🐛 **小红书 `xhslink.cn` 短链识别** — 之前只认 `xhslink.com`，App 分享出来的 `xhslink.cn/o/...` 短链不会走小红书专用解析，最终只截到登录页。`bot.py`（平台白名单 + 短链第一跳解析）和 `xiaohongshu.py`（`is_xhs_url`）都补上 `xhslink.cn`
- 📝 **README 重排** — 安装步骤按"第 0 步到第 8 步"依次排列，快速启动挪到最后；新增环境自查（Python / Homebrew / Xcode 命令行工具）、虚拟环境 `.venv` 安装、X cookies 获取图文步骤、`ENABLE_TRANSCRIBE` 开/关说明、群里使用需给 Bot 管理员权限、常见问题表；开机自启改为用 `run.sh`
- 🔧 **`run.sh`** — 把 `.venv/bin` 加入 `PATH`，让 `whisper`、`yt-dlp` 等命令能被找到；缺 `.env` 的提示补充了检查目录的说明
- 📝 `chmod +x run.sh` 的注释不再和命令写在同一行，避免 zsh 把 `#` 当文件名报错

### 2026-11-17

- 🆕 **小红书国际版 rednote.com + 图文帖** — 新增 `xiaohongshu.py` 直接解析分享页内嵌数据（不再依赖 yt-dlp 的小红书提取器）：视频帖下 CDN 直链发视频+标题+链接，图文帖发相册+标题+正文；`www.rednote.com` 与 `www.xiaohongshu.com` 同样处理。裸请求被甩登录页时自动换无头 Chromium 加载（游客 cookie 由页面 JS 生成，不用登录）；都拿不到回「拿不到这条笔记」提示而不是截登录页。`XHS_COOKIES` 可选

### 2026-11-01

- 🔧 **VPS 截图全开** — `vps/install.sh` 改为装 Playwright + Chromium（放仓库内 `.pw-browsers/`）+ 中文字体，生成的 `.env` 里 `ENABLE_SCREENSHOT="1"`；bot.py 在没有 `DISPLAY` 的 Linux 上把 X 的有头浏览器兜底自动退回 headless。已部署机器：`git pull` → `sudo bash vps/install.sh` → `.env` 改 `ENABLE_SCREENSHOT="1"` → `daemon-reload` + restart
- 🆕 **微信视频号下载（双上游轮换）** — 微信外拿不到视频地址，`weixin_channels.py` 走 snapany 官方 API（`.env` 配 `SNAPANY_API_KEY`，1 积分/条）→ 失败切免费的 anyfetcher（匿名约 2 次/天/IP），解析后直下 mp4 发视频+标题+链接；全失败回「视频号上游失效」并列出各家原因；也可自己在 snapany 网页解析后把 `finder.video.qq.com` 直链发给 bot，直接下载不占额度

### 2026-10-31

- 🔧 **默认只有抖音转文案（定稿）** — 其他平台（X / Instagram / 小红书 / B站 / YouTube 等）默认一律不跑 Whisper，只发 视频+标题/原文+链接，也不归档 pkb；要转录加 `/text` 口令强制
- 🐛 **抖音解析换路径** — 移动端 feed API 已不认 `aweme_id`（实测返回随机推荐流，会下到无关视频），bot.py 改用 `vps/douyin.py` 抓 iesdouyin 分享页内嵌数据，不再依赖 douyin-mcp-server；周检改为真实走一遍解析路径
- 🆕 **功能开关 + VPS 部署** — `.env` 新增 `ENABLE_TRANSCRIBE` / `ENABLE_SCREENSHOT`（填 0 关闭），Playwright 改按需 import，关掉后不装模型和浏览器也能跑；`SAVE_DIR` / `X_COOKIES` / `DOUYIN_COOKIES` 可配；`vps/` 提供 install.sh + systemd 一键部署，详见 `vps/README.md`

### 2026-10-17

- 🐛 **大文件发群报 `Peer id invalid`** — 官方 Pyrogram 2.0.106（2023 年停更）写死群 ID 上限 2147483647，新建群 ID 超限在本地就抛错；MTProto 库换成维护中的分支 kurigram 2.2.26（import 名不变，代码零改动），三个白名单群实测解析正常

### 2026-10-08

- 🆕 **大文件改走 Pyrogram/MTProto 发送（上限 50MB→2GB）** — Bot API 上传硬限 50MB 导致长视频被压成 480×270 极糊；新增 Pyrogram（同一 bot token，MTProto 直连），>50MB 视频直发原画不压缩，X 选档上限放宽到 1900MB 可取 720P 原画；需在 `.env` 填 `TELEGRAM_API_ID`/`TELEGRAM_API_HASH` 启用，留空则维持原 50MB 行为
- ⚠️ **超过 2GB 的视频 TG 仍传不了** — 提示本地路径手动提取

### 2026-09-01

- 🆕 **X 视频下载改走 FxTwitter 直链** — yt-dlp 的 X 提取器被 X API 改版打挂（最新版也报 Could not authenticate you），改用 FxTwitter 给的 video.twimg.com mp4 直链（免鉴权免 cookie），多档码率自动选不超 Telegram 50MB 上限的最高画质，yt-dlp 仅作兜底
- 🔧 **X 视频一律不转文案（定稿）** — X 视频多为无意义内容，默认模式不再试探/转录，只发 视频+推文原文+链接；15 秒语音试探机制废弃（连贯性判定拦不住成人视频）；抖音等其他平台恢复直接全程转录
- 🔧 **恢复：视频发送后保留原片** — 修复 8/18 重构误改的"发完即删"，原视频重新保留在 `~/Downloads/抖音/`，只清理转码副本和失败残留
- 🔧 **yt-dlp 升级 2026.03.17 → 2026.08.19**

### 2026-08-31

- 🆕 **X 文章/长推截图改本地渲染卡片** — 不再用浏览器打开 x.com（headless 被 403、有头逐屏截图对不齐），FxTwitter 数据渲染成本地 HTML 推文卡片后整页截图+精确切分，零重复零遮挡，无需 cookie
- 🆕 **X 卡片截图接 AI 短梳理** — 本地 Ollama qwen2.5:7b 出 3-5 句要点，放 caption 或相册后单发
- 🔧 **X 内容解析改走 FxTwitter API** — X 删光页面 data-testid 且对 headless 一律 403，分类/正文/引用/配图改由 `api.fxtwitter.com` 提供（长推全文、X 文章正文、引用推全文）

### 2026-08-18

- 🔧 **`_process()` 拆分为平台专属 handler** — 消除 500 行巨函数，抖音/bad.news/腾讯新闻/通用 yt-dlp 各自独立

### 2026-05-14 ~ 05-19

- 🆕 **X 长推文全文提取（05-19）** — X Premium 长推（NoteTweet）通过 syndication API 探测，命中后用 Playwright 抓完整正文，覆盖 yt-dlp 截断的 description
- 🆕 **纯视频平台失败时静默（05-18）** — YouTube/Bilibili/Instagram/快手/小红书 下载失败不再响应错误，直接静默跳过
- 🆕 **腾讯新闻视频下载（05-17）** — `news.qq.com` / `view.inews.qq.com` 用 Playwright 拦截 m3u8 + ffmpeg 转封装，失败回退截图
- 🆕 **未知链接智能分流（05-17）** — 未知链接先用 yt-dlp 探测视频，有视频走下载，没视频截图；视频下载失败自动回退截图
- 🆕 **口令控制** — 消息里加 `/skip`/`跳过` 忽略、`/title`/`标题` 只发视频不转文案、`/text`/`文案` 只提取文案不发视频
- 🆕 **启动通知** — bot 启动时自动给 BOT_OWNER 发消息，列出支持口令；新增 `BOT_OWNER` 环境变量
- 🔧 **whisper 试探扩展到所有平台** — 之前只有 X 才截前10秒试探，现在所有平台统一截前15秒，不连贯直接跳过全程转录
- 🔧 **幻觉处理升级** — `clean_hallucination` 新增全局占比检测，幻觉行超过50%直接返回空，解决从头就乱的情况；新增常见幻觉短语黑名单
- 🔧 **文章链接逻辑收紧** — 改为白名单逻辑，只有明确列出的平台才走截图，其余链接一律忽略
- 🆕 **github.com 加入平台列表** — 发 github 链接自动截图发回

### 2026-04-29

- 🆕 **README 顶部新增「快速启动」5 行命令** — clone → 复制 .env.example → 改密 → `./run.sh`，对照即可跑
- 🆕 **新增 `.env.example` 模板** — 配置项 + 注释一目了然，含获取 user ID / 群 ID 的方法
- 🆕 **新增 `run.sh` 启动脚本** — 自动加载 `.env` 后启动 bot，免手动 `export`
- 🔧 **白名单支持多用户 + 多群组** — `ALLOWED_USER` / `ALLOWED_GROUP` 改为支持英文逗号分隔多个 ID，bot.py 内部用 set 判断
- 🔧 **`.gitignore` 追加 `*.log`** — 避免 `bot.log` 等运行时日志意外入库
- 📝 **README 启动章节重写** — 从「编辑 bot.py 填值 + python3 bot.py」改为「复制 .env.example → 填值 + ./run.sh」，与代码实际行为一致

### 2026-04-22

- 🔧 **抖音提取自动重试** — 网络抖动不再直接失败，自动重试 3 次（递增等待 2s→4s），长时间挂机更稳定
- 🆕 **超 50MB 视频自动压缩** — 50~200MB 视频用 ffmpeg 自动压缩到 50MB 以内再发送，超过 200MB 才提示手动提取
- 🔧 **抖音 MCP 请求加 timeout** — 防止网络挂起时无限阻塞，提取页面 15s / 下载视频 60s 超时

### 2026-04-16

- 🆕 **任意文章链接自动截图** — 非视频平台链接自动走 playwright 本地截图，图片+标题+原链接一起发出
- 🆕 **X 文章自动提取** — 隐藏侧栏/登录弹窗，分段滚动截图，内容清晰不压糊
- 🆕 **X/微博视频下载失败自动回退** — 纯文字/图片推文也能通过截图方式发送
- 🔧 **截图体验优化** — 滚动分段截图 + 高 DPR（1200×1600 @2x），发 Telegram 相册更清晰
- 🔧 **图片尺寸规范化（Pillow）** — 单边 >8000px 自动缩放、宽高比 >18:1 自动切分，修复 `Photo_invalid_dimensions`
- 🐛 **修复 whisper 幻觉** — 双层防护：
  * 参数层：`--condition_on_previous_text False`、提高 `--no_speech_threshold` 等
  * 后处理层：清理尾部俄/韩/日/阿/泰/希腊字符混杂的乱码行

### 2026-04-08

- 🆕 **抖音图文笔记提取** — 无需登录直接提取图文笔记的多张图片，作为相册发送
- 🆕 **bad.news 成人内容支持** — 通过 cookies 抓取视频，跳过 whisper 转录直发
- 🔧 **文案发送策略优化** — 视频 caption 随视频发送，超长文案分条发送
- 🐛 修复：caption 截断时保留末尾原链接
- 🐛 修复：whisper 显式指定 turbo 模型，避免回落到默认 small

### 2026-04-03

- 🎉 **项目首次发布**
- 抖音、X/Twitter、YouTube、B站 等多平台视频下载与文案提取
- 集成 Whisper 本地语音转文字
- 集成 Ollama + qwen2.5:7b 本地 AI 文案梳理
- Telegram Bot 白名单保护

---

## ⚠️ 免责声明

本项目仅供学习和个人使用，请遵守相关平台服务条款及当地法律法规。
