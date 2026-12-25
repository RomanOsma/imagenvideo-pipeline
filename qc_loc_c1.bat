@echo off
rem Re-QC de vision SOLO para la ficha LOC-C1 regenerada con img2img SDXL
rem (cartoon 2D -> cartoon 3D estilo Pixar, guion 002 "La Carrera de la
rem Ciudad Monumental", Caceres). El script qc_fichas.py gestiona el ciclo
rem de la REGLA DE ORO de VRAM: Strata off -> LM Studio vision -> Strata on.
rem Informe esperado: produccion\qc_fichas_002_loc_c1_caceres_retest.md
rem Log propio del script: logs\qc_fichas_<fecha_hora>.log
rem Salida de consola volcada a logs\qc_loc_c1_consola.log para poder leer
rem cualquier error sin depender de la ventana.
cd /d "%~dp0"
if not exist logs mkdir logs
echo.
echo ================================================================
echo  LOC-C1: re-QC de vision de la ficha 3D nueva (loc_c1_caceres.png)
echo ================================================================
echo.
echo [QC] Evaluando assets\fichas\loc_c1_caceres.png con LM Studio...
echo      (Strata se detendra unos minutos y se rearrancara al final)
echo.
py qc_fichas.py loc_c1_caceres.png > logs\qc_loc_c1_consola.log 2>&1
echo.
echo [QC] Salida de consola completa:
echo --------------------------------------------------------
type logs\qc_loc_c1_consola.log
echo --------------------------------------------------------
echo.
if exist "produccion\qc_fichas_002_loc_c1_caceres_retest.md" (
  echo [QC] Informe generado: produccion\qc_fichas_002_loc_c1_caceres_retest.md
) else (
  echo [QC] ATENCION: no se genero informe del QC.
  echo      Revisa logs\qc_loc_c1_consola.log y logs\qc_fichas_*.log
)
echo.
echo ================================================================
echo  FIN del re-QC de LOC-C1
echo ================================================================
pause
