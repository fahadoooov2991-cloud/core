@echo off 

:clock
echo ========================
echo          %time%
echo ========================
timeout /t 0 /nobreak >nul
cls
goto clock