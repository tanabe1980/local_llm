param(
    [string]$Model = "gemma4:26b",
    [switch]$SkipPull,
    [switch]$ForcePull
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Test-Command {
    param([string]$Name)

    return (Get-Command $Name -ErrorAction SilentlyContinue) -ne $null
}

function Test-OllamaModelExists {
    param([string]$Name)

    $lines = & ollama list 2>$null
    if ($LASTEXITCODE -ne 0) {
        return $false
    }

    foreach ($line in $lines) {
        if ([string]::IsNullOrWhiteSpace($line)) {
            continue
        }

        if ($line.StartsWith("NAME ")) {
            continue
        }

        $modelName = ($line -split "\s+")[0]
        if ($modelName -eq $Name) {
            return $true
        }
    }

    return $false
}

function Invoke-Ollama {
    param([string[]]$Arguments)

    & ollama @Arguments
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        exit $exitCode
    }
}

Write-Host "=== Gemma4 launcher ===" -ForegroundColor Cyan

if (-not (Test-Command -Name "ollama")) {
    Write-Host "Ollama was not found on PATH." -ForegroundColor Yellow
    Write-Host "Install Ollama for Windows: https://ollama.com/download" -ForegroundColor Green
    exit 1
}

Write-Host "Ollama command found." -ForegroundColor Green
Write-Host "Model: $Model" -ForegroundColor Cyan

$modelExists = Test-OllamaModelExists -Name $Model
$shouldPull = $ForcePull -or (-not $SkipPull -and -not $modelExists)

if ($ForcePull) {
    Write-Host "ForcePull enabled. Refreshing the model before launch..." -ForegroundColor Cyan
}
elseif ($SkipPull) {
    Write-Host "SkipPull enabled. Starting without a separate pull step." -ForegroundColor Yellow
}
elseif ($modelExists) {
    Write-Host "Model already exists locally. Skipping pull." -ForegroundColor DarkGray
}
else {
    Write-Host "Model not found locally. Pulling it now..." -ForegroundColor Cyan
}

if ($shouldPull) {
    Invoke-Ollama -Arguments @("pull", $Model)
}

Write-Host "Starting interactive session. Press Ctrl+C to stop." -ForegroundColor Cyan
Write-Host "If VRAM is tight, try: .\\start_gemma4.ps1 -Model gemma4:e4b" -ForegroundColor Yellow

Invoke-Ollama -Arguments @("run", $Model)
exit $LASTEXITCODE
