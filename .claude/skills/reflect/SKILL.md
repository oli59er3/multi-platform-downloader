---
name: reflect
description: 任务结束时回顾：核对 plan 各步骤，把决策和错误写回 docs/，找出该升格为规则的条目
disable-model-invocation: true
---

1. 对照当前 plan 文件，逐条核对每个 step 是否完成、验证是否通过。
2. 回顾本次任务：
   - 做了哪些非显然的决策 → 按格式追加到 docs/DECISIONS.md
   - 出了哪些错、走了哪些弯路 → 按格式追加到 docs/MISTAKES.md，"防止再犯"写成可执行规则
3. 扫一遍 docs/MISTAKES.md：有没有同类错误出现 2 次以上？有就列出来，建议升格到 CLAUDE.md 硬规则或做成 hook。**改 CLAUDE.md 之前必须等我确认。**
4. 更新 plan 文件的状态和"回顾"部分。
5. `git add docs/ plans/ && git commit -m "reflect: <任务名>"`。
