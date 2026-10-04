param(
  [switch]$LocalOnly
)

$ErrorActionPreference = 'Stop'
$projectRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$flutter = Resolve-Path (Join-Path $PSScriptRoot '..\..\..\work\flutter-sdk\bin\flutter.bat')

Push-Location $projectRoot
try {
  $cloudConfig = Join-Path $projectRoot 'supabase.local.json'
  $flutterArgs = @('build', 'apk', '--release')
  if (Test-Path $cloudConfig) {
    $flutterArgs += "--dart-define-from-file=$cloudConfig"
  } elseif (-not $LocalOnly) {
    throw 'supabase.local.json is required for a cloud-enabled Android release. Pass -LocalOnly only when intentionally building without accounts or sync.'
  }
  & $flutter @flutterArgs
} finally {
  Pop-Location
}
