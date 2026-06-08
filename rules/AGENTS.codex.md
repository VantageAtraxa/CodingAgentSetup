# Codex 适配器

Codex 从 `~/.codex/AGENTS.md` 读取用户级默认配置。仓库内更具体的 `AGENTS.md`、`CLAUDE.md` 或同类项目指令始终优先。

`~/.codex/skills/` 保留给 Codex 自身的系统 skills（如 `.system`）。用户级 skills 存放在 `~/.agents/skills/`。

Codex 沙箱和审批行为遵循本地 `~/.codex/config.toml` 和宿主 OS 配置。Windows 普通非管理员会话使用 `windows.sandbox = "unelevated"`；仅在从提权终端启动 Codex 时使用 `elevated`。
