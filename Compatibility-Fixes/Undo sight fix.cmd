@echo off
title NotRob Sight Fix
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0sightfix.ps1" undo
echo.
pause
