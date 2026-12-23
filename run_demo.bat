@echo off
rem HACK-CAMERA X - demo launcher (synthetic sessions flagged DEMO)
cd /d "%~dp0"
set "PY="
python -c "import sys; sys.exit(0 if sys.version_info>=(3,10) else 1)" >nul 2>nul
if not errorlevel 1 set "PY=python"
if not defined PY (
  py -3 -c "import sys; sys.exit(0 if sys.version_info>=(3,10) else 1)" >nul 2>nul
  if not errorlevel 1 set "PY=py -3"
)
if not defined PY (
  echo [!] Python 3.10+ was not found.
  echo     Install it from https://www.python.org/downloads/ and enable "Add python.exe to PATH".
  pause
  exit /b 1
)
%PY% hackcamx.py --demo %*
if errorlevel 1 pause
