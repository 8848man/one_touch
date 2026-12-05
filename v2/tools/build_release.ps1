# Builds a release APK (default) or a Play Console AAB (-Bundle) and copies it to
# releases/folderssok-<version>-release.apk|.aab
# Usage (from v2/):
#   powershell -ExecutionPolicy Bypass -File tools\build_release.ps1           # APK for testers
#   powershell -ExecutionPolicy Bypass -File tools\build_release.ps1 -Bundle   # AAB for Play Console
# Rules: see v2/AGENTS.md "Build rules". Keep this file ASCII-only (Windows PowerShell 5.1).

param([switch]$Bundle)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot          # v2/
$app = Join-Path $root 'app'
$pubspec = Join-Path $app 'pubspec.yaml'

$match = Select-String -Path $pubspec -Pattern '^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)' | Select-Object -First 1
if (-not $match) { throw "Could not read 'version: x.y.z+n' from $pubspec" }
$versionName = $match.Matches[0].Groups[1].Value
$versionCode = $match.Matches[0].Groups[2].Value

$ext = if ($Bundle) { 'aab' } else { 'apk' }
if ($Bundle -and -not (Test-Path (Join-Path $app 'android\key.properties'))) {
    throw "android\key.properties not found. Play rejects bundles signed with the debug key. See AGENTS.md (Play upload AAB)."
}

$outDir = Join-Path $root 'releases'
$target = Join-Path $outDir "folderssok-$versionName-release.$ext"
if (Test-Path $target) {
    throw "$target already exists. Bump the version in app/pubspec.yaml and build again."
}

Write-Host "Building folderssok $versionName (build $versionCode) ..."
Push-Location $app
try {
    if ($Bundle) { flutter build appbundle --release } else { flutter build apk --release }
    if ($LASTEXITCODE -ne 0) { throw "flutter build $ext failed (exit $LASTEXITCODE)" }
} finally {
    Pop-Location
}

$built = if ($Bundle) {
    Join-Path $app 'build\app\outputs\bundle\release\app-release.aab'
} else {
    Join-Path $app 'build\app\outputs\flutter-apk\app-release.apk'
}
if (-not (Test-Path $built)) { throw "Build output not found: $built" }

New-Item -ItemType Directory -Force -Path $outDir | Out-Null
Copy-Item $built $target
$sizeMb = [math]::Round((Get-Item $target).Length / 1MB, 1)
Write-Host "Done: $target ($sizeMb MB)"
