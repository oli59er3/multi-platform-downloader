# 架构地图

## 一句话
Telegram 收到链接 → 按域名路由到平台处理器 → 下载/提取 → 视需要压缩、转文案、截图 → 回发到 Telegram。

## 模块与边界
- **入口与路由** `bot.py`：`handle()` 收消息、白名单校验；`_process()` 按 `PLATFORMS` 分派到 `_handle_douyin / _handle_xiaohongshu / _handle_weixin_channels / _handle_qqnews / _handle_badnews / _handle_generic_ytdlp`；文章类链接走 `_process_article`。
- **平台模块**：`douyin.py`、`xiaohongshu.py`（requests → Playwright 无头兜底，`NeedLogin`）、`weixin_channels.py`（snapany → anyfetcher）、`fx_twitter.py` / `x_card.py` / `x_long_tweet.py`（X 推文与卡片）、`qq_news_extractor.py`。
- **媒体处理**（bot.py 内）：`_ensure_h264` / `_compress_video`（ffmpeg）、`_send_video`（>50MB 走 Pyrogram，需 TELEGRAM_API_ID/HASH）。
- **转文案**：`_run_whisper` → `clean_hallucination` → `analyze_transcript`（Ollama，>800 字梳理）。开关 `ENABLE_TRANSCRIBE`。
- **截图**：`webpage_screenshot`（Playwright），开关 `ENABLE_SCREENSHOT`。
- **归档**：可选 `~/pkb/tools`，加载失败不影响主流程。
- **部署**：`run.sh`（Mac/VPS 通用）、`vps/install.sh` + `douyin-bot.service`（systemd）。
- **其他**：`douyin-mcp-server/`（独立 MCP 服务）、`langgraph_demo.py`（实验）。

## 关键文件
| 文件 | 作用 | 改它时要注意 |
|---|---|---|
| `bot.py` | 全部路由与发送逻辑（~1800 行） | 改完 `py_compile`；新平台要同时加 `PLATFORMS` / `VIDEO_ONLY` |
| `.env.example` | 所有配置项说明 | 和 `vps/install.sh` 同步 |
| `run.sh` | 启动脚本，设置 PATH | 外部命令找不到先查这里 |
| `CHANGELOG.md` | 按日期的变更记录 | 用户可见改动必写 |

## 脆弱点
- 各平台反爬随时变：小红书自定义 UA 会被甩登录页；视频号上游有额度；抖音探针视频 ID 会失效（`_health_check_douyin`）。
