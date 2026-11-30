@echo off
chcp 65001 >nul
title HomeNX+
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0installateur\menu.ps1"
