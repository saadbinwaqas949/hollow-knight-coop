@echo off
title Hollow Knight Co-op - Install
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\coop.ps1" -Action Install %*
echo.
pause
