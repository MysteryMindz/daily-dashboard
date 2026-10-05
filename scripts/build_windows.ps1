$ErrorActionPreference = 'Stop'
$projectRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$flutter = Resolve-Path (Join-Path $PSScriptRoot '..\..\..\work\flutter-sdk\bin\flutter.bat')
$buildRoot = $projectRoot
$mappedDrive = $null
$pushedLocation = $false

# The Codex workspace path can exceed Windows' legacy 260-character linker
# limit once native plugin subfolders are added. Build through a temporary
# short drive mapping when needed, without moving the repository.
if ($projectRoot.Path.Length -gt 80) {
  $usedDrives = @(Get-PSDrive -PSProvider FileSystem | ForEach-Object { $_.Name })
  $driveName = @('Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z') |
    Where-Object { $_ -notin $usedDrives } |
    Select-Object -First 1
  if (-not $driveName) {
    throw 'No free drive letter is available for the short Windows build path.'
  }
  $mappedDrive = "$driveName`:"
  $parentPath = Split-Path $projectRoot -Parent
  & subst.exe $mappedDrive $parentPath
  if ($LASTEXITCODE -ne 0) {
    throw "Could not create temporary build drive $mappedDrive."
  }
  $buildRoot = "$mappedDrive\$(Split-Path $projectRoot -Leaf)"
}

try {
  Push-Location $buildRoot
  $pushedLocation = $true
  $cloudConfig = Join-Path $buildRoot 'supabase.local.json'
  $flutterArgs = @('build', 'windows', '--release')
  if (Test-Path $cloudConfig) {
    $flutterArgs += "--dart-define-from-file=$cloudConfig"
  } else {
    throw 'supabase.local.json is required for a cloud-enabled Windows release.'
  }
  & $flutter @flutterArgs
} finally {
  if ($pushedLocation) {
    Pop-Location
  }
  if ($mappedDrive) {
    & subst.exe $mappedDrive /d
  }
}
