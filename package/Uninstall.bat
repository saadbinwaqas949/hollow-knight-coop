@echo off
title Hollow Knight Co-op - Uninstall
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\coop.ps1" -Action Uninstall %*
echo.
pause
