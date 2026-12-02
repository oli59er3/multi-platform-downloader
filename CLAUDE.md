# Multi-Platform Downloader（douyin-bot）

## 项目是什么
Telegram Bot：收到链接 → 下载抖音 / X / 小红书(rednote) / YouTube / B站 / 视频号等的视频或图文，回发视频 + 标题/原文；可选本地 Whisper 转文案 + Ollama 梳理。Mac 本地跑，也能用 `vps/` 部署到 Ubuntu。结构和数据流见 docs/ARCHITECTURE.md（需要时读取）。

## 怎么跑 / 怎么验证
- 环境：`.venv`（Python 3.11），依赖见 `vps/requirements.txt`；系统需 ffmpeg；转文案需 `.venv/bin/whisper` + Ollama(qwen2.5:7b)
- 启动：`./run.sh`（加载 .env，把 .venv/bin 加进 PATH 再跑 bot.py）
- 单链接测试：`.venv/bin/python test_download.py <URL>`
- 语法检查：`.venv/bin/python -m py_compile bot.py *.py`
- 平台模块单测：直接 import 对应模块调用（如 `xiaohongshu.fetch_note(url)`）
- 测试 / Lint：暂无自动化测试

## 工作方式（每个任务都遵守）
1. 开始前：读 plans/ 里状态为"进行中"的 plan；新任务先用 plans/_TEMPLATE.md 建一个（一两行的小修可跳过）。
2. 先研究再动手：涉及 3 个以上文件、或改动架构的任务，先写 plan 让我确认再执行。
3. 小步执行：每完成一个 step → 跑验证 → git commit，message 带 step 编号。
4. 不确定就问，不要猜；一次只问一个问题。
5. 动手前检查 docs/MISTAKES.md 里有没有相关的已知坑。
6. 用户可见的行为变更写进 CHANGELOG.md（现象 / 原因 / 改动 / 验证 / 未验证）。
7. 任务结束：运行 /reflect，把决策和错误写回 docs/，更新 plan 状态。

## 硬规则（不可违反）
- 不要 force push、不要 reset --hard、不要删除未提交的改动。
- 不提交 `.env`、`*-cookies.txt`、`*.session`、`*.mp4`、`*.bak`（已在 .gitignore）。
- bot.py 里调用的外部命令（whisper / yt-dlp / ffmpeg）必须能从 `.venv/bin` 或 PATH 找到；新增外部命令时同步改 run.sh 和 vps/install.sh。
- 新增环境变量：同时改 `.env.example`（带中文注释）和 `vps/install.sh` 生成 .env 的部分。
- 只用公开接口 / 游客态；不绕过平台签名或付费墙。
- 修小问题只做最小改动，不顺手改无关内容。
