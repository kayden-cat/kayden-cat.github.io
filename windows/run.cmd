@echo off
rem Run one project script (scripts\<name>.sh) with Git Bash on Windows.
rem Usage:   windows\run.cmd <name> [arguments]
rem Example: windows\run.cmd check
rem Example: windows\run.cmd publish --yes "Add new painting"
rem Names:   dev, check, build, publish, status, optimize-media, check-content
setlocal
if "%~1"=="" (
  echo Usage: windows\run.cmd ^<name^> [arguments]
  echo Names: dev, check, build, publish, status, optimize-media, check-content
  exit /b 2
)

rem Use Git for Windows' own bash. A bare "bash" can be WSL's bash, which cannot see Hugo or ffmpeg.
set "GITBASH=%ProgramFiles%\Git\bin\bash.exe"
if not exist "%GITBASH%" set "GITBASH=%LOCALAPPDATA%\Programs\Git\bin\bash.exe"
if not exist "%GITBASH%" (
  echo Git Bash was not found. Double-click windows\setup.cmd first.
  exit /b 127
)

rem UTF-8 console so the scripts' check marks display correctly.
chcp 65001 >nul

rem Start from the project root; windows/run.sh picks scripts/<name>.sh and passes the rest along.
cd /d "%~dp0.."
"%GITBASH%" windows/run.sh %*
exit /b %ERRORLEVEL%
