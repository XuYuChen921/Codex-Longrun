[CmdletBinding()]
param(
    [string]$ProjectPath = (Get-Location).Path,
    [string]$Task = "",
    [switch]$Force
)

$ErrorActionPreference = "Stop"

function Write-ResultLine {
    param(
        [string]$Label,
        [string]$Value
    )
    Write-Host ("{0}: {1}" -f $Label, $Value)
}

$resolvedProject = Resolve-Path -LiteralPath $ProjectPath
$root = $resolvedProject.Path
$skillRoot = Split-Path -Parent $PSScriptRoot
$templateRoot = Join-Path $skillRoot "assets\project-template"

if (-not (Test-Path -LiteralPath $templateRoot)) {
    throw "Template directory not found: $templateRoot"
}

$created = New-Object System.Collections.Generic.List[string]
$updated = New-Object System.Collections.Generic.List[string]
$skipped = New-Object System.Collections.Generic.List[string]

Get-ChildItem -LiteralPath $templateRoot -Recurse -File -Force |
    Where-Object { $_.Name -ne "AGENTS.longrun.md" } |
    ForEach-Object {
        $relative = $_.FullName.Substring($templateRoot.Length).TrimStart('\', '/')
        $destination = Join-Path $root $relative
        $destinationDir = Split-Path -Parent $destination

        if (-not (Test-Path -LiteralPath $destinationDir)) {
            New-Item -ItemType Directory -Force -Path $destinationDir | Out-Null
        }

        if ((Test-Path -LiteralPath $destination) -and -not $Force) {
            $skipped.Add($relative)
            return
        }

        Copy-Item -LiteralPath $_.FullName -Destination $destination -Force
        if ($Force -and (Test-Path -LiteralPath $destination)) {
            $updated.Add($relative)
        } else {
            $created.Add($relative)
        }
    }

$objectivePath = Join-Path $root ".codex\longrun\OBJECTIVE.md"
if ($Task.Trim().Length -gt 0 -and (Test-Path -LiteralPath $objectivePath)) {
    $taskText = ($Task.Trim() -replace "\r?\n", " ")
    $objective = Get-Content -LiteralPath $objectivePath -Raw
    if ($objective.Contains("[Describe the concrete delegated task here.]")) {
        $objective = $objective.Replace("[Describe the concrete delegated task here.]", $taskText)
        Set-Content -LiteralPath $objectivePath -Value $objective -Encoding UTF8
        $updated.Add(".codex\longrun\OBJECTIVE.md")
    }
}

$snippetPath = Join-Path $templateRoot "AGENTS.longrun.md"
$snippet = Get-Content -LiteralPath $snippetPath -Raw
$agentsPath = Join-Path $root "AGENTS.md"
$startMarker = "<!-- codex-longrun:start -->"
$endMarker = "<!-- codex-longrun:end -->"

if (Test-Path -LiteralPath $agentsPath) {
    $agents = Get-Content -LiteralPath $agentsPath -Raw
    if ($agents.Contains($startMarker)) {
        if ($Force) {
            $pattern = "(?s)" + [regex]::Escape($startMarker) + ".*?" + [regex]::Escape($endMarker)
            $agents = [regex]::Replace($agents, $pattern, $snippet.Trim())
            Set-Content -LiteralPath $agentsPath -Value $agents -Encoding UTF8
            $updated.Add("AGENTS.md")
        } else {
            $skipped.Add("AGENTS.md")
        }
    } else {
        Add-Content -LiteralPath $agentsPath -Value ("`r`n" + $snippet.Trim() + "`r`n") -Encoding UTF8
        $updated.Add("AGENTS.md")
    }
} else {
    Set-Content -LiteralPath $agentsPath -Value ($snippet.Trim() + "`r`n") -Encoding UTF8
    $created.Add("AGENTS.md")
}

Write-ResultLine "Project" $root
Write-ResultLine "Created" ($created -join ", ")
Write-ResultLine "Updated" ($updated -join ", ")
Write-ResultLine "Skipped" ($skipped -join ", ")
Write-Host ""
Write-Host "Next prompt inside this project:"
Write-Host 'Use $codex-longrun and execute the task in .codex/longrun/OBJECTIVE.md. Continue until done criteria pass or a stop rule triggers.'
