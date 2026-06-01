# شغّل OTP محلياً (Gmail SMTP من functions/.env) — بدون Blaze
Set-Location $PSScriptRoot\..
Write-Host "Starting Firebase Functions emulator (OTP)..." -ForegroundColor Cyan
Write-Host "Keep this window open. Then hot-restart Flutter (R)." -ForegroundColor Yellow
firebase emulators:start --only functions
