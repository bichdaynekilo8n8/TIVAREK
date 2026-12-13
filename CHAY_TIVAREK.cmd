@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0scripts\start-mysql.ps1"
set "rc=%ERRORLEVEL%"
if not "%rc%"=="0" pause
exit /b %rc%
