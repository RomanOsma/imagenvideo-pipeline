# Bootstrap 01 del anclaje Fase 3: frame de prueba de Rajar en la
# plaza con FLUX SOLO DE TEXTO (sin IPAdapter, sin ancla img2img).
# Si sale bien, este frame se usa como referencia de identidad+
# localizacion para las demais escenas (bootstrap por escena
# exitosa, decision del director 26-dic tras el fallo de E5).
$ErrorActionPreference = "Continue"
$raiz = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $raiz
$scripto = Join-Path $raiz ".opencode\skills\comfy-artista\generar_comfy.py"
$logDir = Join-Path $raiz "logs"
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }
$log = Join-Path $logDir ("bootstrap_01_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".log")
$prompt = "3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, stylized friendly character bodies, breed-accurate canine heads, warm lighting: a cartoon human runner with the head of a lean scruffy black-and-white border collie with sharp intelligent eyes and an alert determined posture stands alone in the foreground under the stone arcades of the main plaza of Caceres Spain, calm determined expression facing the camera, no other characters, no crowd; UNESCO World Heritage medieval Spanish old town in 3D cartoon style, narrow cobblestone streets, whitewashed facades with stone-framed windows, stone palace-fortress facades with heraldic shields, medieval stone towers above red-tiled roofs, stone arcades of the main plaza, vibrant saturated colors, warm golden hour glow; the medieval stone Torre de Bujaco tower rising in the background; natural human body proportions, fur-covered human limbs, canine heads sitting naturally on human shoulders, every body below the neck is 100 percent human anatomy; warm golden hour light"
Write-Host ("[Bootstrap01] Log: " + $log)
& py $scripto --modo imagen --flujo flux_api.json --prompt $prompt --salida "assets/frames/bootstrap_01_rajar_plaza.png" --timeout 900 2>&1 | Tee-Object -FilePath $log
$ok = Test-Path (Join-Path $raiz "assets\frames\bootstrap_01_rajar_plaza.png")
if ($ok) { Write-Host "[Bootstrap01] Resultado: GENERADO OK" } else { Write-Host "[Bootstrap01] Resultado: FALLO - revisar log" }
Read-Host "Pulsa ENTER para cerrar"
