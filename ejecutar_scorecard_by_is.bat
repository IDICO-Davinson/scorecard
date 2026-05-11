
@echo off
setlocal EnableExtensions

for %%I in ("%~dp0") do set "REPO_ROOT=%%~fI"

call "%REPO_ROOT%deploy\run_prod.bat"
set "RC=%ERRORLEVEL%"

exit /b %RC%
