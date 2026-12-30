@echo off
rem ==============================================================
rem  noche_autonoma.bat - Lanzador desatado de la noche autonoma
rem  Uso: scripts\noche_autonoma.bat [numero_de_rondas]
rem  Default: 5 rondas (tomaB..tomaF, 30 clips).
rem  Ejemplo: scripts\noche_autonoma.bat 1   (solo tomaB)
rem ==============================================================
setlocal
cd /d "%~dp0.."
set RONDAS=%~1
if "%RONDAS%"=="" set RONDAS=5
echo === NOCHE AUTONOMA: %RONDAS% rondas de 6 clips LTX-2 ===
echo Retardo obligatorio de 30 s para permitir la respuesta del agente...
timeout /t 30 /nobreak
powershell -ExecutionPolicy Bypass -File "scripts\noche_autonoma.ps1" -Rondas %RONDAS%
echo.
echo === FINALIZADO. Revisa logs\noche_autonoma_*.log y montages\ ===
pause
