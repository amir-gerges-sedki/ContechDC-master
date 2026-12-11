@echo off
title Contech DC Backend Server
cd /d "%~dp0ContechDC-master"
echo Starting Contech DC Backend on http://127.0.0.1:5055/api ...
node backend/server.js
pause

