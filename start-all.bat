@echo off
title Smart Expense & Shared Flat Budget Tracker
cd /d "%~dp0"

echo =========================================================
echo   Smart Expense ^& Shared Flat Budget Tracker
echo   Course Project: Web Technology (WT)
echo =========================================================
echo.

echo [1/3] Compiling and starting Java REST Backend on port 8085...
cd backend
if not exist "bin" mkdir bin
javac -encoding UTF-8 -d bin src/com/tracker/model/*.java src/com/tracker/util/*.java src/com/tracker/service/*.java src/com/tracker/repository/*.java src/com/tracker/api/*.java
if %errorlevel% neq 0 (
    echo [ERROR] Java compilation failed!
    pause
    exit /b %errorlevel%
)

start "SplitWisePro-Backend" java -cp bin com.tracker.api.ApiServer 8085
cd ..

echo [2/3] Checking Frontend dependencies...
cd frontend
if not exist "node_modules" (
    echo Installing node dependencies...
    call npm install
)

echo [3/3] Launching React Vite dev server on port 3000...
start "SplitWisePro-Frontend" cmd /c "npm run dev -- --host 127.0.0.1 --port 3000"

echo.
echo Application is starting!
echo  - Backend API: http://localhost:8085/api/health
echo  - Frontend UI: http://localhost:3000/
echo.
pause
