@echo off
rem QC de las 7 fichas de la Fase 2 (guion 002, Caceres).
rem Ventana desatada: el timeout de OpenCode no puede matar este proceso.
rem Ciclo regla de oro de VRAM: Strata se detiene, LM Studio hace el QC y se
rem rearranca Strata al final (todo dentro de qc_fichas.py).
cd /d "%~dp0.."
py scripts\qc_fichas.py
echo.
echo ================================================================
echo  QC TERMINADO. Informe: produccion\qc_fichas_002.md
echo  Log: logs\qc_fichas_*.log
echo ================================================================
pause
