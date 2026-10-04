$ErrorActionPreference = 'Stop'
$projectRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$flutter = Resolve-Path (Join-Path $PSScriptRoot '..\..\..\work\flutter-sdk\bin\flutter.bat')

Push-Location $projectRoot
try {
  $cloudConfig = Join-Path $projectRoot 'supabase.local.json'
  $flutterArgs = @('build', 'apk', '--release')
  if (Test-Path $cloudConfig) {
    $flutterArgs += "--dart-define-from-file=$cloudConfig"
  }
  & $flutter @flutterArgs
} finally {
  Pop-Location
}
