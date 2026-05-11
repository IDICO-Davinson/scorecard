@echo off
setlocal
pushd "%~dp0"
powershell -ExecutionPolicy Bypass -NoProfile -File "%~dp0deploy\deploy.ps1"
set RC=%ERRORLEVEL%
popd
if %RC% neq 0 (
    echo.
    echo === FALLO el deploy. Revisa el mensaje de arriba. ===
    pause
    exit /b %RC%
)
echo.
pause
