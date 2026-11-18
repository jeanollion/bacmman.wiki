@echo off
rem Double-click launcher for install-fiji-wsl.ps1 (bypasses the PowerShell execution policy for this script only).
rem Extra arguments are forwarded, e.g.:  install-fiji-wsl.bat -UiScale 2   or   install-fiji-wsl.bat -Uninstall
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-fiji-wsl.ps1" %*
pause
