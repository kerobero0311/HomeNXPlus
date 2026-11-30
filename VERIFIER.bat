@echo off
chcp 65001 >nul
title HomeNX+ - Bilan de sante de la carte
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0installateur\verifier.ps1" %*
echo.
echo Ouvre docs\tableau_de_bord.html et charge le rapport verif_*.json du dossier rapports.
pause
