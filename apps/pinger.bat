@echo off
mode con: cols=30 LINES:20
ping -n 1 "%~1"
pause >nul