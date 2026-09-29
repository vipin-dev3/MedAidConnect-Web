@echo off
title MedAidConnect Backend
echo ==========================================
echo Starting MedAidConnect Django ASGI Server
echo ==========================================
cd /d "%~dp0"
call .\venv\Scripts\activate.bat
python manage.py runserver 0.0.0.0:8000
pause
