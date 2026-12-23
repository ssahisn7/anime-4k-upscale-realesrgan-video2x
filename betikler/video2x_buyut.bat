@echo off
title Video2X ile video buyutme
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0video2x_buyut.ps1" %*
echo.
pause
