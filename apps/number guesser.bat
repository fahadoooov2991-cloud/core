@echo off
title Number Guesser
color 0B

set /a number=%random% %% 10 + 1

:game
cls
echo ==========================
echo      NUMBER GUESSER
echo ==========================
echo.
set /p guess=Guess a number (1-10): 

if %guess%==%number% goto win
if %guess% LSS %number% echo Too low!
if %guess% GTR %number% echo Too high!

echo.
pause
goto game

:win
echo.
echo Correct! You won!
pause
exit