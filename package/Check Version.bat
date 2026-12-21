@echo off
title Hollow Knight Co-op - Check Version
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\coop.ps1" -Action Check %*
echo.
pause
