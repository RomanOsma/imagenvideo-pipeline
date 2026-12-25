@echo off
rem Convierte la ficha LOC-C1 de cartoon 2D a cartoon 3D estilo Pixar (via 1,
rem aprobada por el usuario el 25-dic): img2img SDXL con el flujo
rem flujos\sdxl_img2img_api.json sobre assets\lugares\image_e58b362a.jpeg
rem (plaza con torre y arcos, aprobada como cartoon 2D por el QC de lugares).
rem FIX 26-dic #1: el primer intento fallo con HTTP 400 porque el nodo
rem   VAEEncode tenia la entrada "samples" en vez de "pixels"; corregido
rem   en flujos\sdxl_img2img_api.json y validado contra /object_info.
rem FIX 26-dic #2: la salida de ambos pasos se vuelca a logs\img2img_loc_c1.log
rem   y se re-muestra con "type", para poder leer cualquier error sin
rem   depender de lo que se vea en la ventana.
rem Paso 1: generar_comfy.py (detiene Strata, renderiza con SDXL img2img
rem   denoise 0.6 conservando la arquitectura, lo rearranca al final).
rem Paso 2: qc_fichas.py loc_c1_caceres.png (re-QC de vision; informe en
rem   produccion\qc_fichas_002_loc_c1_caceres_retest.md).
cd /d "%~dp0"
if not exist logs mkdir logs
echo.
echo ================================================================
echo  LOC-C1: img2img SDXL  de cartoon 2D a cartoon 3D Pixar
echo  Log de todo el proceso: logs\img2img_loc_c1.log
echo ================================================================
echo.
echo [PASO 1/2] Generando con ComfyUI (detiene Strata unos minutos)...
py .opencode\skills\comfy-artista\generar_comfy.py --modo imagen --flujo sdxl_img2img_api.json --imagen "assets\lugares\image_e58b362a.jpeg" --prompt "3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, soft rounded volumetric shapes, subsurface scattering, stylized friendly rendering, warm lighting. Location model sheet of the medieval Spanish old town of Caceres, UNESCO World Heritage: stone arcades of the main plaza, a medieval stone tower rising above red-tiled roofs, narrow cobblestone streets, whitewashed facades with stone-framed windows, stone palace-fortress facades with heraldic shields, vibrant saturated colors, warm golden hour glow. Stylized 3D cartoon architecture with smooth rounded surfaces and painted textures, bright cheerful daylight, no people anywhere." --salida "assets\fichas\loc_c1_caceres.png" > logs\img2img_loc_c1.log 2>&1
if errorlevel 1 (
  echo.
  echo [FAIL] La generacion img2img fallo. Log completo abajo:
  echo --------------------------------------------------------
  type logs\img2img_loc_c1.log
  echo --------------------------------------------------------
  echo NO se ejecuta el re-QC. NO relanzar sin leer el log de arriba.
) else (
  echo.
  echo [OK] LOC-C1 generada con SDXL img2img. Re-QC de vision en curso...
  py qc_fichas.py loc_c1_caceres.png >> logs\img2img_loc_c1.log 2>&1
  echo.
  echo [QC] Resultado del re-QC (log completo abajo):
  echo --------------------------------------------------------
  type logs\img2img_loc_c1.log
  echo --------------------------------------------------------
)
echo.
echo ================================================================
echo  FIN. Informe del re-QC: produccion\qc_fichas_002_loc_c1_caceres_retest.md
echo ================================================================
pause