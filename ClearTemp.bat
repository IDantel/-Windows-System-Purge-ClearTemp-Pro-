@echo off
chcp 65001 >nul
net session >nul 2>&1
if %errorLevel% neq 0 (
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

cd /d "%~dp0"
set "PS_FILE=ClearTemp.ps1"

if exist "%PS_FILE%" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_FILE%"
) else (
    echo [!] Ошибка: Файл %PS_FILE% не найден в папке с батником.
    pause
)