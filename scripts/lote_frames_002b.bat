@echo off
cd /d "D:\proyectos\ImagenVideo"
powershell -ExecutionPolicy Bypass -NoLogo -File "%~dp0lote_frames_002b.ps1"
exit /b %ERRORLEVEL%