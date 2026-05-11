@echo off
setlocal
pushd "%~dp0"
powershell -ExecutionPolicy Bypass -NoProfile -File "%~dp0deploy\sanitize.ps1"
set RC=%ERRORLEVEL%
popd
if %RC% neq 0 (
    echo.
    echo === FALLO sanitize. Revisa el mensaje de arriba. ===
    pause
    exit /b %RC%
)
echo.
pause
