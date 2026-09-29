@echo off
title MedAidConnect Frontend Web
echo ==========================================
echo Starting MedAidConnect Production Web Server
echo URL: http://localhost:3000
echo ==========================================
cd /d "%~dp0"
.\venv\Scripts\python.exe -m http.server 3000 --directory frontend\build\web
pause
