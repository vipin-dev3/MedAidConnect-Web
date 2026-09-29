@echo off
title MedAidConnect Next.js Web Frontend
echo ========================================================
echo Starting MedAidConnect Next.js Modern Web App
echo URL: http://localhost:3000
echo ========================================================
cd /d "%~dp0web"
call npm run dev -- -p 3000
pause
