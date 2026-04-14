# Gemma4 local launcher

This repository provides a small PowerShell launcher for running Gemma4 with Ollama on Windows.

## Requirements

1. Install Ollama for Windows.
2. Make sure `ollama` is available on `PATH`.
3. Run the script from PowerShell.

Download:

`https://ollama.com/download`

## Basic usage

Run the default model:

```powershell
.\start_gemma4.ps1
```

Run a lighter model:

```powershell
.\start_gemma4.ps1 -Model "gemma4:e4b"
```

Skip the explicit pull step:

```powershell
.\start_gemma4.ps1 -SkipPull
```

Force a refresh before launch:

```powershell
.\start_gemma4.ps1 -ForcePull
```

## What the script does

1. Checks whether `ollama` is installed.
2. Detects whether the selected model already exists locally.
3. Pulls the model only when needed, unless `-SkipPull` is used.
4. Starts `ollama run` and returns Ollama's exit code.
