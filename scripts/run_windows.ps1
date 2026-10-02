$ErrorActionPreference = 'Stop'
$projectRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$flutter = Resolve-Path (Join-Path $PSScriptRoot '..\..\..\work\flutter-sdk\bin\flutter.bat')
Push-Location $projectRoot
try {
  & $flutter run -d windows
} finally {
  Pop-Location
}
