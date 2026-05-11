
@echo off
setlocal EnableExtensions

set "REPO_ROOT=%~dp0.."
set "ENV_FILE=%REPO_ROOT%\config\env.local.txt"

if not exist "%ENV_FILE%" (
  echo ERROR: No se encontro "%ENV_FILE%"
  exit /b 1
)

for /f "usebackq tokens=1,* delims==" %%A in ("%ENV_FILE%") do (
  if not "%%A"=="" if not "%%A:~0,1%"=="#" set "%%A=%%B"
)

if "%KNIME_EXE%"=="" set "KNIME_EXE=C:\Program Files\KNIME\knime.exe"
if "%KNIME_WORKSPACE%"=="" (
  echo ERROR: Falta KNIME_WORKSPACE en config\env.local.txt
  exit /b 1
)
if "%WORKFLOW_NAME%"=="" set "WORKFLOW_NAME=KNIME_project_scorecard_by_is"

set "WORKFLOW_DIR=%KNIME_WORKSPACE%\%WORKFLOW_NAME%"

if not exist "%KNIME_EXE%" (
  echo ERROR: No se encontro KNIME en "%KNIME_EXE%"
  exit /b 1
)

if not exist "%WORKFLOW_DIR%\workflow.knime" (
  echo ERROR: No se encontro el workflow en "%WORKFLOW_DIR%"
  exit /b 1
)

"%KNIME_EXE%" ^
  -nosplash ^
  -reset ^
  -application org.knime.product.KNIME_BATCH_APPLICATION ^
  -workflowDir="%WORKFLOW_DIR%"

exit /b %ERRORLEVEL%
