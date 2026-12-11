@echo off
if not exist "%~dp0scripts\Engelle.ps1" (
    echo Zip dosyasini once bir klasore cikarin, sonra bu dosyayi calistirin.
    pause
    exit /b 1
)
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath \"%~f0\" -Verb RunAs"
    exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Engelle.ps1"
