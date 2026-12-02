---
name: catchup
description: session 开始时恢复上下文：读取进行中的 plan、最近的决策和错误记录、git 状态，汇报现状和下一步
disable-model-invocation: true
---

1. 读 plans/ 下状态为"进行中"或"暂停"的 plan 文件（CLAUDE.md 已自动加载，不用重读）。
2. 读 docs/MISTAKES.md 最近 5 条、docs/DECISIONS.md 最近 3 条。
3. 运行 `git status` 和 `git log --oneline -10`。
4. 用不超过 10 行汇报：当前任务、做到哪个 step、有没有未提交改动、建议的下一步。
5. 不要开始改代码，等我确认。
