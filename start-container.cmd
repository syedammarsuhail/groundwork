@echo off
rem Starts Groundwork in Docker and opens the page. It needs only Docker Desktop.
title Groundwork
cd /d "%~dp0"
set FILE=compose.yaml
set BOX=groundwork
echo.
echo   1  Groundwork, for your own clouds and servers
echo   2  Try it: with a test server on this computer. Free, no cloud needed.
echo.
choice /c 12 /n /m "Choose 1 or 2: "
if errorlevel 2 set FILE=compose.try.yaml& set BOX=groundwork-try-groundwork-1
docker info >nul 2>&1 || (echo Docker is not running. Open Docker Desktop, wait until it is ready, and try again.& pause & exit /b 1)
docker compose -f %FILE% up -d --wait || (echo Groundwork did not start. The lines above say why.& pause & exit /b 1)
set CODE=
for /f "tokens=2 delims=:" %%c in ('docker logs %BOX% 2^>^&1 ^| findstr /c:"Setup code:"') do set CODE=%%c
set PAGE=http://localhost:8080/app
if defined CODE set PAGE=http://localhost:8080/setup#%CODE: =%
start "" "%PAGE%"
echo.
echo Groundwork is running at http://localhost:8080. You can close this window.
echo To stop it: docker compose -f %FILE% stop
pause
