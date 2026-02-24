#!/usr/bin/env pwsh

function Get-CandidateLauncherPaths {
  $localAppData = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path $HOME "AppData\Local" }
  return @(
    (Join-Path $localAppData "Epic Games\Launcher\EpicGamesLauncher.exe"),
    "C:\Users\epic\AppData\Local\Epic Games\Launcher\EpicGamesLauncher.exe",
    "C:\Users\epic\Epic Games\Launcher\Portal\Binaries\Win64\EpicGamesLauncher.exe",
    (Join-Path $env:ProgramFiles "Epic Games\Launcher\Portal\Binaries\Win64\EpicGamesLauncher.exe"),
    (Join-Path ${env:ProgramFiles(x86)} "Epic Games\Launcher\Portal\Binaries\Win64\EpicGamesLauncher.exe"),
    (Join-Path $env:ProgramFiles "Epic Games\Launcher\Engine\Binaries\Win64\EpicGamesLauncher.exe")
  )
}

function Resolve-EpicLauncherPath {
  foreach ($candidate in (Get-CandidateLauncherPaths)) {
    if ($candidate -and (Test-Path -LiteralPath $candidate)) {
      return $candidate
    }
  }
  return $null
}

function Start-Fortnite {
  param (
    [Parameter(Mandatory = $true)]
    [string]$LauncherPath
  )
  Write-Host "[+] Launching Fortnite..." -ForegroundColor Cyan
  Start-Process -FilePath $LauncherPath -ArgumentList "-com.epicgames.launcher://apps/Fortnite?action=launch&silent=true"
}

function Start-EpicLauncher {
  param (
    [Parameter(Mandatory = $true)]
    [string]$LauncherPath
  )
  Write-Host "[+] Opening Epic Games Launcher..." -ForegroundColor Green
  Start-Process -FilePath $LauncherPath
}

function Invoke-EpicCommand {
  param (
    [string]$Command
  )
  $clientPath = Resolve-EpicLauncherPath
  if (-not $clientPath) {
    Write-Host "[!] Epic Games Launcher not found in any known path." -ForegroundColor Red
    return
  }

  switch ($Command) {
    "fn" { Start-Fortnite -LauncherPath $clientPath }
    default { Start-EpicLauncher -LauncherPath $clientPath }
  }
}

Invoke-EpicCommand -Command $args[0]
