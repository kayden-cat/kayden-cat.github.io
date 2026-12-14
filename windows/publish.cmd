@echo off
rem Double-click to publish: shrink new media, run checks, save (commit) and upload (push).
rem The live site updates about 1 minute after the upload.
setlocal
set "MSG="
set /p "MSG=What did you change? Type a short English sentence and press Enter: "
if not defined MSG (
  echo No message typed. Nothing was published.
  pause
  exit /b 1
)
call "%~dp0run.cmd" publish "%MSG%"
pause
