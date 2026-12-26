@echo off
rem QC de las 5 imagenes cartoon de Caceres generadas con nano banana online
rem (assets/lugares/image_*.jpeg). Ventana desatada: el timeout de OpenCode no
rem puede matar este proceso. Ciclo regla de oro dentro de qc_lugares.py:
rem Strata off -> LM Studio vision (1 imagen/llamada) -> Strata on.
cd /d "%~dp0.."
py scripts\qc_lugares.py
echo.
echo ================================================================
echo  QC TERMINADO. Informe: produccion\qc_lugares_nanobanana.md
echo  Log: logs\qc_lugares_*.log
echo ================================================================
pause
