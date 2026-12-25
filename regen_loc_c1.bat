@echo off
rem Regenera la ficha LOC-C1 (casco antiguo de Caceres) con estilo cartoon v4.
rem El QC senalo FALLO ESTILO: salio fotorrealista (ancla de las fotos Street View).
rem Ventana desatada: el timeout de OpenCode no puede matar este proceso.
rem Paso 1: generar_comfy.py (detiene Strata, renderiza con FLUX, lo rearranca).
rem Paso 2: qc_fichas.py loc_c1_caceres.png (re-QC SOLO de esta ficha: Strata off
rem -> LM Studio vision -> Strata on; informe en produccion\qc_fichas_002_loc_c1_caceres_retest.md).
cd /d "%~dp0"
py .opencode\skills\comfy-artista\generar_comfy.py --modo imagen --prompt "3D cartoon illustration in Pixar-style CGI animation style, vibrant saturated colors, warm golden hour glow, stylized friendly rendering with soft rounded shapes, explicitly NOT photorealistic, no photographic realism, no realistic textures, no grain. A location model sheet of the medieval Spanish old town of Caceres, UNESCO World Heritage: narrow cobblestone streets, whitewashed facades with stone-framed windows, stone palace-fortress facades with heraldic shields, a medieval stone tower rising above red-tiled roofs, stone arcades of the main plaza, a gothic stone arch with heraldic carvings. Single coherent wide view of the old town, bright cheerful daylight, no people anywhere." --salida "assets/fichas/loc_c1_caceres.png"
if errorlevel 1 (
  echo.
  echo [FAIL] La generacion fallo. NO se ejecuta el re-QC. Revisa el mensaje de arriba.
) else (
  echo.
  echo [OK] LOC-C1 regenerada en cartoon v4. Re-verificando con el modelo de vision...
  py qc_fichas.py loc_c1_caceres.png
)
echo.
echo ================================================================
echo  FIN. Re-QC: produccion\qc_fichas_002_loc_c1_caceres_retest.md
echo ================================================================
pause
