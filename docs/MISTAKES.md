# 错误记录

> 每条一段，最新在上。"防止再犯"必须写成可执行的规则，不能写"下次注意"。

## 2026-12-09 · 换到 Linux systemd 后 journal 里看不到最新日志
- 现象：Mac 终端跑 `./run.sh` 时日志实时显示；VPS 用 systemd 跑后，`journalctl` 停在几小时前，"收到消息"成批出现
- 原因：stdout 是终端时 Python 行缓冲；systemd 下是管道，变成块缓冲，攒满几 KB 才写，被杀时丢失
- 修复：bot.py 启动时 `sys.stdout.reconfigure(line_buffering=True)`；service 模板加 `PYTHONUNBUFFERED=1`（commit cde4334）
- 防止再犯：后台运行（systemd/launchd/nohup）的 Python 服务必须设置无缓冲或行缓冲输出；排查时先确认日志时间戳是否跟得上
- 状态：[已修复]

## 2026-12-02 · 新设备上转文案报 `[Errno 2] No such file or directory: 'whisper'`
- 现象：bot 运行时调用 whisper 失败
- 原因：whisper 装在 `.venv/bin`，但子进程 PATH 里没有它
- 修复：run.sh 启动前 `export PATH="$PWD/.venv/bin:$PATH"`（commit 13fbd96）
- 防止再犯：始终用 `./run.sh` 启动，不要直接 `python bot.py`；新增外部命令要确认 `.venv/bin` 或 PATH 能找到
- 状态：[已修复] [已写入 CLAUDE.md 硬规则]

## 2026-11-17 · 给 Playwright 指定桌面 Chrome UA 被小红书甩到 /login
- 现象：自定义 UA 打开 rednote 笔记页跳登录
- 原因：游客 cookie 由页面 JS 生成，自定义 UA 触发风控
- 修复：不设 UA，用 Playwright 默认 UA
- 防止再犯：xiaohongshu.py 的浏览器上下文不要传 user_agent
- 状态：[已记录]
