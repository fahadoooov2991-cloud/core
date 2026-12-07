@echo off 
chcp 65001 >nul
for /f %%A in ('echo prompt $E ^| cmd') do set "esc=%%A"


:command
set /p command=choice:
if /i "%command%"=="note edit" goto note
if /i "%command%"=="note /d" dir /b "C:\Users\fahad\Documents\core\data\notesdata"
echo.
pause >nul
goto command

:note
cls
echo %esc%[38;2;0;0;100m                                    __
echo %esc%[38;2;0;0;150m                       ____  ____  / /____
echo %esc%[38;2;0;50;200m                     / __ \/ __ \/ __/ _ \
echo %esc%[38;2;0;100;255m                    / / / / /_/ / /_/  __/
echo %esc%[38;2;0;180;255m                   /_/ /_/\____/\__/\___/
echo %esc%[0m 
echo.




set /p note=note:
set /p save=save? y/n  

if /i "%save%"=="n" goto :note
if /i "%save%"=="y" (
set /p name=name:
echo %note% >> %name%.txt
move %name%.txt "%USERPROFILE%\Documents\core\data\notesdata"
)

echo.

echo             ╔─────────────────────────────────────────────────────────────────────╗
echo             │ %note%                                                              │
echo             │                                                                     │
echo             │                                                                     │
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