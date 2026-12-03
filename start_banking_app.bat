@echo off
setlocal
cd /d "%~dp0backend"
start "AegisVault Banking Server" .\.venv\Scripts\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 8000
timeout /t 2 /nobreak >nul
start "" "http://127.0.0.1:8000"
echo AegisVault Online Banking started at http://127.0.0.1:8000
