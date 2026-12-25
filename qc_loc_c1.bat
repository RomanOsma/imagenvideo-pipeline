@echo off
rem Re-QC de la ficha LOC-C1 (guion 002, Caceres) despues de sustituir la imagen
rem por la version cartoon aprobada del QC de lugares (nano banana, e58b362a).
rem Ventana desatada: el timeout de OpenCode no puede matar este proceso.
rem Ciclo regla de oro de VRAM: Strata se detiene, LM Studio hace el QC y se
rem rearranca Strata al final (todo dentro de qc_fichas.py).
cd /d "%~dp0"
py qc_fichas.py loc_c1_caceres.png
echo.
echo ================================================================
echo  QC TERMINADO. Informe: produccion\qc_fichas_002_loc_c1_caceres_retest.md
echo  Log: logs\qc_fichas_*.log
echo ================================================================
pause
