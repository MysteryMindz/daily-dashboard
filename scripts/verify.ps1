$ErrorActionPreference = 'Stop'
$projectRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$flutter = Resolve-Path (Join-Path $PSScriptRoot '..\..\..\work\flutter-sdk\bin\flutter.bat')
$dart = Resolve-Path (Join-Path $PSScriptRoot '..\..\..\work\flutter-sdk\bin\dart.bat')
Push-Location $projectRoot
try {
  & $dart format --set-exit-if-changed lib test
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  & $flutter analyze --no-pub
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  & $flutter test --no-pub
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  & $flutter build web --release --no-pub
  exit $LASTEXITCODE
} finally {
  Pop-Location
}
