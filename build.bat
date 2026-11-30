@echo off
title MineWays 2.0 - Made by Digo
cd /d "%~dp0"

call npm install
if errorlevel 1 goto fail

set "CACHE=%LOCALAPPDATA%\electron-builder\Cache\winCodeSign"
set "TOOLS=%CACHE%\winCodeSign-2.6.0"

if not exist "%TOOLS%\rcedit-x64.exe" (
    echo Preparing winCodeSign...
    if not exist "%CACHE%" mkdir "%CACHE%"
    curl -L -f -s -o "%CACHE%\wcs.7z" https://github.com/electron-userland/electron-builder-binaries/releases/download/winCodeSign-2.6.0/winCodeSign-2.6.0.7z
    if errorlevel 1 goto fail
    node_modules\7zip-bin\win\x64\7za.exe x -y -bd "%CACHE%\wcs.7z" "-o%TOOLS%" >nul 2>&1
    del "%CACHE%\wcs.7z" >nul 2>&1
)

call npm run build
if errorlevel 1 goto fail

echo.
echo Done: folder dist\MineWays-2.0.exe
pause
exit /b 0

:fail
echo.
echo Build failed.
pause
exit /b 1