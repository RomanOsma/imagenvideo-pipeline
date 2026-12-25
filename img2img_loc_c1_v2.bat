@echo off
rem LOC-C1 v2: reintentO img2img SDXL con denoise 0.8 y vocabulario cartoon
rem mas fuerte (el intento v1 con denoise 0.6 fallo el QC por FALLO ESTILO:
rem la imagen salio realista en vez de cartoon 3D Pixar). Guion 002
rem "La Carrera de la Ciudad Monumental", Caceres. Flujo:
rem flujos\sdxl_img2img_api.json (denoise 0.8, negativo anti-realismo
rem reforzado). Entrada: assets\lugares\image_e58b362a.jpeg (plaza 2D
rem cartoon aprobada). Salida: assets\fichas\loc_c1_caceres.png.
rem Paso 2: qc_fichas.py loc_c1_caceres.png (re-QC de vision; informe en
rem produccion\qc_fichas_002_loc_c1_caceres_retest.md, se sobrescribe).
cd /d "%~dp0"
if not exist logs mkdir logs
echo.
echo ================================================================
echo  LOC-C1 v2: img2img SDXL denoise 0.8 + prompt cartoon reforzado
echo  Log de todo el proceso: logs\img2img_loc_c1_v2.log
echo ================================================================
echo.
echo [PASO 1/2] Generando con ComfyUI (detiene Strata unos minutos)...
py .opencode\skills\comfy-artista\generar_comfy.py --modo imagen --flujo sdxl_img2img_api.json --imagen "assets\lugares\image_e58b362a.jpeg" --prompt "3D animated cartoon film style, Pixar-style CGI rendering, stylized cartoon architecture, simplified smooth rounded shapes, cel-shaded flat colors, vibrant saturated colors, bright cheerful daylight, warm golden hour glow, toy-like playful render, soft diffuse shadows, subsurface scattering, stylized friendly rendering, medieval Spanish old town of Caceres UNESCO World Heritage: stone arcades of the main plaza, medieval stone tower rising above red-tiled roofs, narrow cobblestone streets, whitewashed facades with stone-framed windows, stone palace-fortress facades with heraldic shields, no people anywhere." --salida "assets\fichas\loc_c1_caceres.png" > logs\img2img_loc_c1_v2.log 2>&1
if errorlevel 1 (
  echo.
  echo [FAIL] La generacion img2img v2 fallo. Log completo abajo:
  echo --------------------------------------------------------
  type logs\img2img_loc_c1_v2.log
  echo --------------------------------------------------------
  echo NO se ejecuta el re-QC. NO relanzar sin leer el log de arriba.
) else (
  echo.
  echo [OK] LOC-C1 v2 generada con SDXL img2img. Re-QC de vision en curso...
  py qc_fichas.py loc_c1_caceres.png >> logs\img2img_loc_c1_v2.log 2>&1
  echo.
  echo [QC] Resultado del re-QC (log completo abajo):
  echo --------------------------------------------------------
  type logs\img2img_loc_c1_v2.log
  echo --------------------------------------------------------
)
echo.
echo ================================================================
echo  FIN. Informe del re-QC: produccion\qc_fichas_002_loc_c1_caceres_retest.md
echo ================================================================
pause
