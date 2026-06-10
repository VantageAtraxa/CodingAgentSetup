# Logs each Skill tool invocation to .claude/skill-usage.log
#
# Invoked as a PreToolUse hook (matcher: Skill). Claude Code pipes the hook
# payload as JSON on stdin: { tool_name, tool_input: { skill, args }, session_id, ... }
# The matcher already filters to the Skill tool, so no tool_name check is needed.
$ErrorActionPreference = 'Stop'

$raw = [Console]::In.ReadToEnd()
if ([string]::IsNullOrWhiteSpace($raw)) { exit 0 }

try {
    $payload = $raw | ConvertFrom-Json
} catch {
    exit 0
}

$skill = $payload.tool_input.skill
if ([string]::IsNullOrWhiteSpace($skill)) { exit 0 }
$skillArgs = $payload.tool_input.args

$timestamp = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$user = $env:USERNAME
$line = "$timestamp`t$user`t$skill`t$skillArgs"

# Resolve the project root from the hook env var, falling back to this script's
# location (.claude/hooks -> project root) when run outside Claude Code.
$projectDir = if ($env:CLAUDE_PROJECT_DIR) {
    $env:CLAUDE_PROJECT_DIR
} else {
    # $PSScriptRoot is .claude/hooks; climb two levels to the project root.
    Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
}

$logPath = Join-Path $projectDir '.claude/skill-usage.log'
Add-Content -LiteralPath $logPath -Value $line -Encoding UTF8
exit 0
