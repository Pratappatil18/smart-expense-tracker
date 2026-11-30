# PowerShell one-click launcher for Smart Expense Tracker
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Root

Write-Host "=========================================================" -ForegroundColor Cyan
Write-Host "  Smart Expense & Shared Flat Budget Tracker" -ForegroundColor Yellow
Write-Host "  Course Project: Web Technology (WT)" -ForegroundColor Cyan
Write-Host "=========================================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "[1/3] Compiling and starting Java REST Backend on port 8085..." -ForegroundColor Green
Set-Location "$Root\backend"
if (!(Test-Path "bin")) { New-Item -ItemType Directory -Path "bin" | Out-Null }
$srcs = Get-ChildItem -Recurse -Filter *.java -Path "src" | ForEach-Object { $_.FullName }
javac -encoding UTF-8 -d bin $srcs

Start-Process java -ArgumentList "-cp bin com.tracker.api.ApiServer 8085" -WindowStyle Normal

Write-Host "[2/3] Checking Frontend..." -ForegroundColor Green
Set-Location "$Root\frontend"
if (!(Test-Path "node_modules")) {
    Write-Host "Installing npm dependencies..." -ForegroundColor Yellow
    npm install
}

Write-Host "[3/3] Starting React Vite dev server on port 3000..." -ForegroundColor Green
Start-Process npm -ArgumentList "run dev -- --host 127.0.0.1 --port 3000" -WindowStyle Normal

Write-Host ""
Write-Host "Application is live!" -ForegroundColor Green
Write-Host "  - Backend API: http://localhost:8085/api/health"
Write-Host "  - Frontend UI: http://localhost:3000/"
Write-Host ""
Start-Sleep -Seconds 2
Start-Process "http://localhost:3000/"
