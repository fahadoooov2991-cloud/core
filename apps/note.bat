@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul

for /f %%A in ('echo prompt $E ^| cmd') do set "esc=%%A"

:command
set /p "command=choice: "

if /i "!command!"=="note edit" goto note
if /i "!command!"=="note /d" goto list

echo.
pause >nul
goto command

:list
dir /b "%~dp0..\data\notesdata"
echo.
pause >nul
goto command

:note
cls
echo %esc%[38;2;0;0;100m                                    \_\_
echo %esc%[38;2;0;0;150m                       \_\_\_\_  \_\_\_\_  / /\_\_\_\_
echo %esc%[38;2;0;50;200m                     / \_\_ \\/ \_\_ \\/ \_\_/ \_ \\
echo %esc%[38;2;0;100;255m                    / / / / /\_/ / /\_/  \_\_/
echo %esc%[38;2;0;180;255m                   /\_/ /\_/\\_\_\_\_/\\_\_/\\_\_/
echo %esc%[0m
echo.

set "note="
set /p "note=note: "
set "save="
set /p "save=save? y/n: "

if /i "!save!"=="n" goto note
if /i "!save!"=="y" (
    set "name="
    set /p "name=name: "
    echo (!note!>>"!name!.txt"
    move "!name!.txt" "%~dp0..\data\notesdata"
)

echo.
echo             ╔─────────────────────────────────────────────────────────────────────╗
echo             │ !note!
echo             │                                                                     │
echo             │                                                                     │
echo             │                                                                     │
echo             │                                                                     │
echo             │                                                                     │
echo             │                                                                     │
echo             │                                                                     │
echo             │                                                                     │
echo             ╚─────────────────────────────────────────────────────────────────────╝

pause >nul
goto command