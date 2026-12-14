@echo off
title core
chcp 65001 >nul
for /F %%A in ('echo prompt $E ^| cmd') do set "esc=%%A"
setlocal EnableDelayedExpansion


set "reset=%esc%[0m"
set "purple=%esc%[95m"
set "black=%esc%[30m"
set "red=%esc%[31m"
set "green=%esc%[32m"
set "yellow=%esc%[33m"
set "blue=%esc%[34m"
set "magenta=%esc%[35m"
set "cyan=%esc%[36m"
set "white=%esc%[37m"

set "gray=%esc%[90m"
set "brightred=%esc%[91m"
set "brightgreen=%esc%[92m"
set "brightyellow=%esc%[93m"
set "brightblue=%esc%[94m"
set "brightmagenta=%esc%[95m"
set "brightcyan=%esc%[96m"
set "brightwhite=%esc%[97m"


:checkuser
if exist "C:\Users\fahad\Documents\CORE\data\userdata\ownerlog.txt" (
    goto menu
) else (
set /p username=username:  
goto :menu
)

:menu
cls
echo %esc%[38;2;216;180;254m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;206;170;252m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;196;160;250m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠖⠃⠀⠀⠀⡁⠀⠀⠀⠀⠀⠐⠆⠀⠀⠀⠀⠀⠀⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡠⢔⡤⠊⠁⠀⠀⠀⠀⠀
echo %esc%[38;2;186;150;248m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠁⠀⠀⠀⠁⠀⠀⠘⠁⢀⠀⠀⠀⠀⢈⠓⠂⠠⡄⠀⠈⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣠⣶⠿⠞⠋⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;176;140;246m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠒⠁⠀⠠⡚⠁⢀⣙⣀⣈⡩⠬⢁⠀⢑⠶⠤⡆⠤⡀⠀⠀⠀⠀⠀⠀⢀⠴⢲⣋⣽⣷⠟⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;166;130;244m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠁⠀⢠⠀⠀⣶⠃⠗⣡⣶⣮⣿⡿⠿⠿⢿⣿⣷⣶⣤⣤⠤⠴⠦⠬⣤⣤⠄⣉⠉⠝⢲⣿⡷⠻⠂⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;156;120;242m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠀⠀⠀⠀⠁⡀⡸⠁⣰⣿⡿⠛⠋⣁⡀⠤⠤⢄⡀⠈⠛⢯⣿⣟⣾⣶⣶⣮⣭⣵⣾⣿⣟⠿⠉⢨⠖⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;146;115;240m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢠⠀⢠⠳⡧⣻⡿⠋⢀⠒⠉⠀⠀⠀⠀⠀⠀⠉⠢⠀⠀⠙⠛⣻⣿⣿⣿⢿⣿⣿⠟⡱⠖⠊⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;136;110;238m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠁⢠⣧⠓⣾⣿⠁⠀⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⢦⣠⣾⣿⠿⣿⣿⣿⡿⣫⠏⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;126;105;236m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡀⠀⠂⢃⣸⣿⠇⢠⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣠⣴⣿⠟⢿⠁⠸⡿⣿⣯⡶⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;116;100;234m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠁⢘⡄⠘⣿⣿⠀⠸⡀⠀⠀⠀⠀⠀⢀⣀⣴⣾⣿⡿⡟⡋⠐⡇⠀⢸⣿⣿⠃⠀⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;106;100;232m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢡⠘⢰⣿⡿⡆⠀⣇⠀⣀⣠⣤⣶⣿⢷⢟⠻⠀⠈⠀⠀⠀⡇⠀⣼⣿⣿⠂⠀⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;96;100;230m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⠔⢀⡴⢯⣾⠟⡏⢀⣠⣿⣿⣿⣟⢟⡋⠅⠘⠉⠀⠀⠀⠀⢀⠀⠁⢠⣿⣟⠃⠀⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;86;100;228m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢠⠞⣻⣷⡿⢙⣩⣶⡿⠿⠛⠉⠑⢡⡁⠀⠀⠀⠀⠀⠀⢀⠔⠁⠀⣰⣿⣿⡟⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;76;100;226m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣡⣾⣥⣾⢫⡦⠾⠛⠙⠉⠀⠀⢀⣀⠀⠈⠙⠓⠦⠤⠤⠀⠘⠁⢀⡤⣾⡿⠏⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;66;100;224m⠀⠀⠀⠀⠀⠀⠀⠀⠔⣴⣾⣿⣿⢟⢝⠢⠃⢀⣤⢴⣾⣮⣷⣶⢿⣶⡤⣐⡀⠀⣠⣤⢶⣪⣿⣿⡿⠟⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;56;100;222m⠀⠀⠀⠀⠀⠀⡀⣦⣾⡿⡛⠵⠺⢈⡠⠶⠿⠥⠥⡭⠉⠉⢱⡛⠻⠿⣿⣿⣿⣿⣿⠿⠿⠿⠟⠭⠛⠂⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;46;100;220m⠀⠀⠀⢀⢴⠕⣋⠝⠕⠐⠀⠔⠉⠀⠀⠀⠀⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠁⠉⠁⠁⠁⠁⠈⠀⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;37;99;235m⢀⣠⠁⠈⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;37;99;235m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[38;2;37;99;235m⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
echo %esc%[0m
echo                                         welcome.
echo _______________________________________________________________________________
echo.
echo %gray%[app]%reset% %brightblue%core%reset%           %yellow%[loc]%reset% menu      %brightcyan%[user]%reset% %username%
echo.
set /p command=/%green%%login%%reset%~$


if /i "%command%"=="cls" goto menu
if /i "%command%"=="installed apps" goto apps
if /i "%command%"=="system tools" goto systemtools
if /i "%command%"=="echo" goto echo
if /i "%command%"=="help" goto help
if /i "%command%"=="date" (
date
pause >nul 
goto :menu
)
if /i "%command%"=="reboot" (
start "" "%~f0"
    exit
)



echo.
[%red%error%reset%] command not found.!
pause >nul
goto menu

:echo 
set /p echo=echo 
echo %green%%echo%%reset%
echo.
pause >nul
goto menu





:systemtools
echo %esc%[38;2;255;0;0m
echo %esc%[38;2;255;15;25m                                             ░██
echo %esc%[38;2;255;30;50m  ░███████     ░██    ░██     ░███████     ░████████     ░███████     ░█████████████
echo %esc%[38;2;255;45;75m ░██           ░██    ░██    ░██              ░██       ░██    ░██    ░██   ░██   ░██
echo %esc%[38;2;255;60;100m ░███████     ░██    ░██     ░███████        ░██       ░█████████    ░██   ░██   ░██
echo %esc%[38;2;255;80;130m       ░██    ░██   ░███           ░██       ░██       ░██           ░██   ░██   ░██
echo %esc%[38;2;255;110;155m░███████      ░█████░██     ░███████         ░████     ░███████     ░██   ░██   ░██
echo %esc%[38;2;255;145;185m                     ░██
echo %esc%[38;2;255;180;215m               ░███████
echo %esc%[0m

echo      ╔────────────────────────────────────────────────────────────────────────╗
echo      │                                                                        │
echo      │     [network]                                                          │
echo      │                                                                        │
echo      │     [clock]                                                            │
echo      │                                                                        │
echo      │     [taskmanger]                                                       │         
echo      │                                                                        │ 
echo      │     [settings]                                                         │
echo      │                                                                        │
echo      │                                                                        │
echo      │                                                                        │
echo      │                                                                        │
echo      │                                                                        │
echo      │                                                                        │
echo      ╚────────────────────────────────────────────────────────────────────────╝
echo.

set /p system=choice:
if /i "%system%"=="network" ipconfig /all
if /i "%system%"=="clock" start "" %USERPROFILE%\core\apps\system tools\clock.bat
if /i "%system%"=="cls" goto menu 
if /i "%system%"=="settings" goto settings
if /i "%system%"=="taskmanger" goto taskmanger

echo.
echo [%red%error%reset%] command not found.!
pause >nul
goto systemtools





set /p clock=
if /i "%clock%"=="cls" goto menu


:apps 
for /f "delims=" %%F in ('dir /b "%USERPROFILE%\Documents\core\apps"') do echo %ESC%[94m%%F%ESC%[0m
set /p app=
if /i "%app%"=="number guesser.bat" call "%USERPROFILE%\Documents\core\apps\number guesser.bat"
if /i "%app%"=="note.bat" call "%USERPROFILE%\Documents\core\apps\note.bat"
if /i "%app%"=="cls" goto menu
if /i "%app%"=="BatEditor.ps1" call "%USERPROFILE%\Documents\core\apps\batch edit.bat"
echo.
[%red%error%reset%] command is not found
pause >nul
goto apps 

:settings 
echo %esc%[38;2;216;180;254m ████ █████ █████ █████ ███ █   █  ███   ████
echo %esc%[38;2;176;145;249m █     █       █     █    █  ██  █ █     █
echo %esc%[38;2;126;115;239m  ███  ████    █     █    █  █ █ █ █  ██  ███
echo %esc%[38;2;76;100;235m     █ █       █     █    █  █  ██ █   █     █
echo %esc%[38;2;37;99;235m ████  █████   █     █   ███ █   █  ███  ████

echo %esc%[0m
echo.

echo %gray%%reset% %brightblue%core%reset%           %yellow%[loc]%reset% settings      %brightcyan%[user]%reset% %login%
echo.


echo [%cyan%window size%reset%]

echo [%cyan%color tool%reset%]


echo [%red%exit%reset%]
echo.

set /p settings=%green%choice%reset%:





if "%settings%"=="window size" (
set /p line=lines= 
set /p cols=cols=  
mode con:    cols=%cols% lines=%lines%
    goto :settings
)

if "%settings%"=="color tool" (
echo 0 = %black%black%reset% 
echo 1 = %blue%blue%reset%
echo 2 = %green%green%reset%
echo 3 = %red%red%reset%
echo 4 = %purple%purple%reset%
echo 5 = %yellow%yellow%reset%
echo 6 = %white%white%reset%
set /p color2=choice: 
)
    if "%color2%"=="0" (
goto :menu
color 0
)

    if "%color2%"=="1" color 1 (
        goto :menu 
        color 1
)

    if "%color2%"=="2" color 2 (
    goto :menu 
        color 2
)


    if "%color2%"=="3" color 3 (
        goto :menu 
        color 3
)


    if "%color2%"=="4" color 4 (
        goto :menu 
        color 4
)


    if "%color2%"=="5" color 5 (
        goto :menu 
        color 5
)

    if "%color2%"=="6" color 6 (
    goto :menu 
        color 6
)

    if "%color2%"=="7" color 7 (
goto :menu 
        color 7
)


echo. 
cls
echo [%red%error%reset%] command not found.!
pause >nul
goto :settings

:help 
echo ================================================
echo                  commands
echo ================================================
echo apps > installed apps
echo system > system tools 
echo clear screen > cls
echo echo > display text
echo settings > settings
echo reboot > restart core
echo ================================================
echo.
   

:taskmanger
set "task0=cls"
set "task1=list /p"
set "task2=kill /p"
set "task3=kill /f /p"
set "task4=task /f /n"
set "task5=help"


set /p task=%USERPROFILE%~$
if "%task%"=="exit" goto :menu
if /i "%task%"=="%task0%" cls 
if /i "%task%"=="%task1%" tasklist
if /i "%task%"=="%task2%" set /p taskname=task name: & taskkill /im %green%"%taskname%"
if /i "%task%"=="%task3%" set /p taskname=task name: & taskkill /f /im %green%"%taskname%"
if /i "%task%"=="%task4%" set /p taskname=task name: & tasklist | findstr /I %green%"%taskname%" 
if /i "%task%"=="task -help" goto :help1
if /i "%task%"=="%task5%" goto help1 
%reset%
pause >nul




:help1
cls
echo Type one of these commands at the prompt:
echo.
echo list /p       - List all running processes
echo kill /p       - Close a process by its image name
echo kill /f /p    - Force close a process by its image name
echo task /f /n    - Find a process by name
echo task -help          - Show this page
echo.
echo Examples:
echo   list /p
echo   task /f /n
echo   Enter LeagueClient.exe when asked for a task name.
echo.
echo Warning: Force closing a process can cause unsaved work to be lost.
if errorlevel 0 (
    cls
goto taskmanger
)
echo.
pause
