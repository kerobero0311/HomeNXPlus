@echo off
chcp 65001 >nul
title HomeNX+ - Mises a jour
echo Met a jour Hekate, Atmosphere et les applis deja installees par HomeNX+.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0installateur\maj.ps1" %*
echo.
pause
