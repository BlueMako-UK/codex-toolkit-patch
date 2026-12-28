@echo off
setlocal
set "CODEX_GIT_EXEC_PATH="
set "CODEX_BASH="
for /f "delims=" %%I in ('git.exe --exec-path 2^>nul') do set "CODEX_GIT_EXEC_PATH=%%I"
if defined CODEX_GIT_EXEC_PATH set "CODEX_BASH=%CODEX_GIT_EXEC_PATH:/=\%\..\..\..\bin\bash.exe"
if exist "%CODEX_BASH%" goto run
set "CODEX_BASH=%ProgramFiles%\Git\bin\bash.exe"
if exist "%CODEX_BASH%" goto run
set "CODEX_BASH=%LocalAppData%\Programs\Git\bin\bash.exe"
if exist "%CODEX_BASH%" goto run
echo Git for Windows is required: https://gitforwindows.org/
pause
exit /b 1

:run
set "CHERE_INVOKING=1"
pushd "%~dp0" || exit /b 1
"%CODEX_BASH%" --login ./install.sh
set "CODEX_EXIT=%ERRORLEVEL%"
popd
if not "%CODEX_EXIT%"=="0" pause
exit /b %CODEX_EXIT%
