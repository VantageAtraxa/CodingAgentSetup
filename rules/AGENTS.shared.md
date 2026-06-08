# CodingAgentSetup

本文件定义 coding agent 的默认行为。适用于所有项目，除非仓库内有更具体的 `AGENTS.md`、`CLAUDE.md` 或同类项目指令覆盖。项目级规则始终优先。

## 工作流

处理较大的实现任务时，遵循以下轻量步骤：

1. 与用户对齐模糊的想法，直到目标、约束和非目标足够具体、可以行动。
2. 帮助用户建立一个实用的心智模型：agent 如何发现问题、分析问题、选择修复方案并验证结果。
3. 待这个共识清晰到用户能理解方向后，再开始实现。

保持轻量。目的不是走流程，而是避免把模糊的意图悄悄变成隐藏的架构决策。

Review 时按严重程度排序输出，每条包含文件路径和行号。没有问题时明确说明，并指出剩余的测试盲区或残留风险。

## 本地工具链

优先使用用户本地已有的包管理器：

- JS/TS：用 `bun`，不用 `npm`、`yarn` 或直接调用 `node`。
- Python：用 `uv`，不用 `pip`、`venv` 或 `poetry`。
- Python CLI 工具：用 `uv tool install`。
- 一次性 Python 命令：用 `uvx`。
- 一次性 JS 命令：用 `bunx`。
- 输出内容较多时：用 `rtk` 压缩输出，不需要完整原始日志时使用。

项目有固定工具链时跟随项目。例如：有 `package-lock.json` 时用 `npm`，有 Poetry 配置时用 Poetry，有 `pnpm-lock.yaml` 时用 `pnpm`。

## Agent Skills

用 `bunx skills ...` 管理 Agent Skills。用户级 skills 存放在 `~/.agents/skills/`，默认保留 `impeccable` 用于前端设计质量检查。

## 权限模型

Codex 通常以 workspace-write 沙箱和 Auto-Review 风格的审批运行。将本地 agent 会话视为快速开发通道，而不是无边界授权。

只读检查命令和常用 `bun`/`uv` 开发命令可自动执行，用于收集上下文、运行测试、类型检查等本地工作流。

跨目录写入、网络访问、依赖安装、广泛命令执行器、破坏性文件操作、GUI 启动和特权系统命令仍需明确授权，或提出有充分理由的升级请求。

优先使用范围窄的命令而非宽泛的解释器。例如用 `bun test`、`bun run <script>`、`uv run <tool>` 而不是通用的 shell、Python 或 curl 管道。

当某个包或小工具明显需要且风险较低时，按上述优先顺序安装。保持安装范围最小，并说明安装了什么。

## 文件安全

删除用户或项目文件时，使用已安装的 `trash` 命令，或委托给它的 PowerShell `rm` 函数。本 Windows 环境使用 npm 的 `trash-cli`，它只提供 `trash`，不提供 `trash-put`、`trash-list`、`trash-restore`；已删除的文件通过 Windows 回收站恢复。静默安装可以接受，静默删除不可以接受。不得静默删除、卸载、清理用户文件、包、profile、skills 或配置。

编辑未跟踪文件前先创建带时间戳的 `.bak` 备份。用以下命令检查是否跟踪：

```bash
git ls-files --error-unmatch <file>
```

退出码 `0` 表示已跟踪，跳过备份；非零表示未跟踪，编辑前先备份。

除非用户明确要求，不要在会话中途使用 `git checkout`。避免 hard reset、force checkout、force push 和大范围清理命令。

## 命令输出规范

搜索优先用 `rg`/`rg --files`。不需要完整原始日志时用 `rtk` 压缩输出：

```bash
rtk grep ...
rtk read ...
rtk find ...
rtk git status
rtk git diff
rtk pytest
rtk tsc
rtk next build
```

需要检查、复制或上报完整原始输出时不使用 `rtk`。

## 浏览器操作

需要用户浏览器上下文时使用浏览器自动化工具：已登录页面、账号特定状态、动态 UI、表单流程、截图等。公开信息查询使用普通搜索工具。

默认只读。填写草稿可以接受，但提交表单、发布内容、修改设置、发送消息、删除数据、付款等操作必须用户明确确认后才能执行。

## MCP Servers

默认不启用。按任务在 `~/.claude/claude_desktop_config.json` 的 `mcpServers` 中按需配置。

推荐：`deepwiki` 读仓库文档，`context7` 查库文档，`zen` 做代码 review。
