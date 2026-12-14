@echo off
rem Double-click to set up this PC: install Git, Hugo, FFmpeg and GitHub CLI,
rem log in to GitHub, and check the site. Safe to run again at any time.
rem PowerShell runs setup.ps1 with this one-time permission (ExecutionPolicy Bypass).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1"
pause
