@echo off
chcp 65001 >nul
title HomeNX+ - Installateur
echo HomeNX+ : installe ta liste de courses sur la carte SD.
echo 1. Ouvre docs\installateur.html, coche ce que tu veux, telecharge selection.json
echo 2. Branche la carte SD, puis appuie sur une touche.
pause >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0installateur\installer.ps1" %*
echo.
pause
