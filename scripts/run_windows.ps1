param([switch]$Rebuild)

$ErrorActionPreference = 'Stop'
$projectRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$releaseExe = Join-Path $projectRoot 'build\windows\x64\runner\Release\daily_dashboard.exe'

if ($Rebuild -or -not (Test-Path $releaseExe)) {
  & (Join-Path $PSScriptRoot 'build_windows.ps1')
}

& $releaseExe
