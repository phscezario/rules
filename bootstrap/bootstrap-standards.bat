@echo off
setlocal
pushd "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0bootstrap-standards.ps1" %*
set "EXITCODE=%ERRORLEVEL%"
popd
set "KEEP=0"
for %%A in (%*) do (
    if /I "%%~A"=="-DryRun" set "KEEP=1"
    if /I "%%~A"=="-KeepScript" set "KEEP=1"
)
if not "%EXITCODE%"=="0" goto done
if "%KEEP%"=="1" goto done
if exist "%~dp0..\VERSION" if exist "%~dp0..\tooling\scripts\init-project.ps1" goto done
(goto) 2>nul & del "%~f0"
:done
exit /b %EXITCODE%
