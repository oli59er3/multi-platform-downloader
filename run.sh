#!/bin/bash
# 启动 douyin-bot：加载 .env 后运行 bot.py
# 优先用本目录 .venv（VPS 由 install.sh 创建），否则 Homebrew python3.11（Mac）/ 系统 python3（Linux）
set -e
cd "$(dirname "$0")"

if [ ! -f .env ]; then
    echo "❌ 缺少 .env 文件"
    exit 1
fi

set -a
source .env
set +a

if [ -x .venv/bin/python ]; then
    # 让子进程能找到 .venv 里的 whisper、yt-dlp 等命令
    export PATH="$PWD/.venv/bin:$PATH"
    # VPS：Chromium 由 vps/install.sh 装在仓库内 .pw-browsers/
    [ -d .pw-browsers ] && export PLAYWRIGHT_BROWSERS_PATH="$PWD/.pw-browsers"
    exec .venv/bin/python bot.py
fi
# 没有 .venv：Mac 用 Homebrew 的 python3.11，Linux 用 PATH 里的 python3.11 / python3
for py in /opt/homebrew/bin/python3.11 python3.11 python3; do
    if command -v "$py" >/dev/null 2>&1; then
        exec "$py" bot.py
    fi
done
echo "❌ 找不到 Python：请先建 .venv（Linux 见 vps/README.md，Mac 见 README 第 2、3 步）"
exit 1
