# 规则文件说明

## 文件结构

```
rules/AGENTS.shared.md   — 通用规则，所有 agent 共享
rules/AGENTS.codex.md    — Codex 专用适配
rules/CLAUDE.md          — Claude Code 专用适配
rules/AGENTS.windows.md  — Windows 环境规则
```

## 合并逻辑

安装时 `setup-windows.ps1` 将规则文件合并写入：

- Claude Code：`AGENTS.shared.md` + `AGENTS.windows.md` + `CLAUDE.md` → `~/.claude/CLAUDE.md`
- Codex：`AGENTS.shared.md` + `AGENTS.windows.md` + `AGENTS.codex.md` → `~/.codex/AGENTS.md`

## 优先级

项目级规则文件（仓库内的 `AGENTS.md` / `CLAUDE.md`）始终覆盖用户级规则。

## 各章节说明

| 章节 | 作用 |
|---|---|
| Workflow | 实现前对齐需求，review 按严重程度排序 |
| Local Toolchain | JS 用 bun，Python 用 uv，输出压缩用 rtk |
| Agent Skills | skills 存放路径，默认保留 impeccable |
| Permission Model | 只读操作免确认，破坏性操作必须明确授权 |
| File Safety | 删文件走回收站，未跟踪文件先备份 |
| Command Output Discipline | 搜索用 rg，压缩输出用 rtk |
| Browser Use | 默认只读，提交/发布前必须用户确认 |
| MCP Servers | 默认不启用，按任务按需配置 |
| Sub-agents | 存放在 ~/.claude/agents/，不自动触发 |
| Custom Commands | 存放在 ~/.claude/commands/，/project: 调用 |
