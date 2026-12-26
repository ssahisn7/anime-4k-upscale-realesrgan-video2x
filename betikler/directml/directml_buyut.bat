@echo off
chcp 65001 >nul
set PYTHONIOENCODING=utf-8
if not exist "%~dp0tools\python\python.exe" (
  echo Once directml_kur.bat calistirin.
  pause
  exit /b 1
)
"%~dp0tools\python\python.exe" "%~dp0directml_buyut.py" %*
echo.
pause
