# Build GoUni release APK — output also saved to build_apk.log (readable if terminal glitches).
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $root

$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
$log = Join-Path $root "build_apk.log"

Write-Host "Building release APK... (log: build_apk.log)" -ForegroundColor Cyan
Write-Host "Close Chrome / flutter run first to free RAM." -ForegroundColor Yellow

& flutter build apk --release *>&1 | Tee-Object -FilePath $log

if ($LASTEXITCODE -eq 0) {
    $apk = Join-Path $root "build\app\outputs\flutter-apk\app-release.apk"
    Write-Host ""
    Write-Host "SUCCESS: $apk" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "BUILD FAILED — open build_apk.log for full error text." -ForegroundColor Red
    exit 1
}
