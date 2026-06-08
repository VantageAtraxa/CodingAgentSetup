# Windows 环境

本项目使用 `winget` 安装系统工具。安装脚本默认交互式运行，`-Yes` 接受所有推荐选项，`-NonInteractive` 使用保守默认值。

Windows 安装应确保 PowerShell 7（`pwsh`）已安装，将当前用户执行策略设为 `RemoteSigned`，并在检测到 Windows Terminal 配置时将 PowerShell 7 设为默认 profile。

安装脚本写入的 PATH 更新仅在当前会话生效，重新打开 PowerShell 后才读取 profile 变更。

工具安装和更新在用户选择的范围内可以非交互执行。卸载、删除、清理操作不得静默执行。

## Windows Shell 默认别名

启用 Unix 风格别名后，PowerShell 保持对 Unix 习惯友好：

- `ls` → `eza --icons=auto`
- `ll` → `eza --icons=auto -la`
- `la` → `eza --icons=auto -a`
- `bcat` → `bat`
- `grep` → `rg`
- `find` → `fd`
- `du` → `dust`
- `df` → `duf`
- `pps` → `procs`
- `top` → `btm`
- `bdiff` → `delta`
- `rm` → `trash`（回收站），永不使用 `Remove-Item` 永久删除

同时保留 `which`、`touch`、`open`、`head`、`tail`、`less`、`wc`、`uptime`、`pkill` 辅助函数。配置好后用 `z`/zoxide 作为首选目录跳转工具。

需要压缩 token 较多的命令输出时从 `rtk-ai/rtk` 安装 RTK。
