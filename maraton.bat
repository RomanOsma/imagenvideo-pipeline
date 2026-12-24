@echo off
REM Lanzador de un clic para el maraton nocturno (ventana propia,
REM fuera de timeouts de OpenCode). El .ps1 se auto-localiza a la raiz.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0maraton_nocturno.ps1"
pause