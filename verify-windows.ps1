param(
    [string]$StatePath = (Join-Path $HOME '.CodingAgentSetup\windows-selection.json'),
    [switch]$Recommended
)

$ErrorActionPreference = 'Continue'

$failures = 0
$warnings = 0

function Ok {
    param([Parameter(Mandatory = $true)][string]$Message)
    Write-Host "ok: $Message"
}

function Warn {
    param([Parameter(Mandatory = $true)][string]$Message)
    $script:warnings += 1
    Write-Warning $Message
}

function Fail {
    param([Parameter(Mandatory = $true)][string]$Message)
    $script:failures += 1
    Write-Host "fail: $Message" -ForegroundColor Red
}

function Require-Command {
    param([Parameter(Mandatory = $true)][string]$Name)
    $cmd = Get-Command $Name -ErrorAction SilentlyContinue
    if ($cmd) {
        Ok "$Name -> $($cmd.Source)"
    } else {
        Fail "missing command: $Name"
    }
}

function Recommend-Command {
    param([Parameter(Mandatory = $true)][string]$Name)
    $cmd = Get-Command $Name -ErrorAction SilentlyContinue
    if ($cmd) {
        Ok "$Name -> $($cmd.Source)"
    } else {
        Warn "missing recommended command: $Name"
    }
}

function Test-RtkCommand {
    $previousErrorActionPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $versionOutput = & rtk --version 2>&1
        if ($LASTEXITCODE -ne 0) { return $false }

        $helpOutput = & rtk --help 2>&1
        if ($LASTEXITCODE -ne 0) { return $false }

        $probeText = (@($versionOutput) + @($helpOutput)) -join "`n"
        return (($probeText -match '(?m)^rtk\s+\d') -and ($probeText -like '*token-optimized output*'))
    } catch {
        return $false
    } finally {
        $ErrorActionPreference = $previousErrorActionPreference
    }
}

function Check-File {
    param([Parameter(Mandatory = $true)][string]$Path)
    if (Test-Path -LiteralPath $Path -PathType Leaf) {
        Ok "$Path exists"
    } else {
        Fail "$Path is missing"
    }
}

function Check-Contains {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Pattern,
        [Parameter(Mandatory = $true)][string]$Label
    )
    if ((Test-Path -LiteralPath $Path -PathType Leaf) -and ((Get-Content -LiteralPath $Path -Raw) -like "*$Pattern*")) {
        Ok $Label
    } else {
        Fail $Label
    }
}

Write-Host 'Coding Agents Windows verification'
Write-Host "PowerShell: $($PSVersionTable.PSVersion)"

Require-Command 'pwsh'

$currentUserPolicy = Get-ExecutionPolicy -Scope CurrentUser
if ($currentUserPolicy -eq 'RemoteSigned' -or $currentUserPolicy -eq 'Unrestricted' -or $currentUserPolicy -eq 'Bypass') {
    Ok "CurrentUser execution policy permits local scripts: $currentUserPolicy"
} else {
    Fail "CurrentUser execution policy may block setup scripts: $currentUserPolicy"
}

$state = $null
if (Test-Path -LiteralPath $StatePath -PathType Leaf) {
    try {
        $state = Get-Content -LiteralPath $StatePath -Raw | ConvertFrom-Json
        Ok "loaded setup selection state: $StatePath"
    } catch {
        Warn "could not parse setup selection state: $StatePath"
    }
} else {
    Warn "setup selection state not found: $StatePath"
}


$profilePaths = @(
    (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1'),
    (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'PowerShell\Microsoft.PowerShell_profile.ps1')
)
if ((-not $state) -or $state.ProfileSelected) {
    foreach ($profilePath in $profilePaths) {
        if ((Test-Path -LiteralPath $profilePath -PathType Leaf) -and ((Get-Content -LiteralPath $profilePath -Raw) -like '*# BEGIN Coding Agents ergonomics*')) {
            Ok "$profilePath contains Coding Agents profile block"
        } else {
            Fail "$profilePath does not contain Coding Agents profile block"
        }
        if ($state -and $state.UnixAliasesSelected) {
            if ((Test-Path -LiteralPath $profilePath -PathType Leaf) -and ((Get-Content -LiteralPath $profilePath -Raw) -like '*# BEGIN Coding Agents Unix aliases*')) {
                Ok "$profilePath contains Coding Agents Unix alias block"
            } else {
                Fail "$profilePath does not contain Coding Agents Unix alias block"
            }
        }
    }
}

Write-Host ''
Write-Host "summary: $failures failure(s), $warnings warning(s)"
if ($failures -gt 0) {
    exit 1
}
