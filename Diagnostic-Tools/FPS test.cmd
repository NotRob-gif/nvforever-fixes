@echo off
setlocal EnableExtensions DisableDelayedExpansion
title FPS test by NotRob
rem Optional first argument is the folder containing ModOrganizer.exe.
set "MO=%~1"
if not defined MO set "MO=C:\Games\The Best of Times"
set "SYS=%SystemRoot%\System32"
if /i "%~2"=="--check" goto check

"%SYS%\tasklist.exe" /fi "imagename eq nvforever.exe" /nh 2>nul | "%SYS%\find.exe" /i "nvforever.exe" >nul
if not errorlevel 1 goto open
"%SYS%\tasklist.exe" /fi "imagename eq ModOrganizer.exe" /nh 2>nul | "%SYS%\find.exe" /i "ModOrganizer.exe" >nul
if not errorlevel 1 goto open
if not exist "%MO%\ModOrganizer.exe" goto missing

rem These only make the game write extra timing lines in its own log, for this one start.
set "NVF_FPS_LOG=5"
set "NVF_PLAY_TEST_SAMPLE=10"
set "NVF_PLAY_TEST_PROFILE=10"
set "NVF_PLAY_TEST_PROFILE_COUNTS=1"
start "" /d "%MO%" "%MO%\ModOrganizer.exe" "moshortcut://:NVForever"
if errorlevel 1 exit /b 1
exit /b 0

:open
echo The game or Mod Organizer is still open.
echo Close it, then run this again.
echo.
pause
exit /b 1

:missing
echo Could not find Mod Organizer in "%MO%".
echo Nothing was started.
echo.
pause
exit /b 1

:check
if not exist "%MO%\ModOrganizer.exe" exit /b 1
echo Found Mod Organizer. No program was started.
exit /b 0
