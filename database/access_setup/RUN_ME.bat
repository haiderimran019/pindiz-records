@echo off
echo Finishing Pindiz.accdb with Microsoft Access...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build_access.ps1"
echo.
pause
