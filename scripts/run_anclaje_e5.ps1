# Test E5 del bucle de anclaje Fase 3: reintento IPAdapter con
# referencia v2 de cabeza grande. Identico a E4 salvo prefix y
# referencia. Mismo prompt de un solo personaje (Rajar humano).
$ErrorActionPreference = "Continue"
$raiz = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $raiz
$scripto = Join-Path $raiz ".opencode\skills\comfy-artista\generar_comfy.py"
$logDir = Join-Path $raiz "logs"
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }
$log = Join-Path $logDir ("anclaje_e5_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".log")
$prompt = "3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, stylized friendly character bodies, breed-accurate canine heads, warm lighting: ONE single cartoon human runner with the head of a lean scruffy black-and-white border collie with sharp intelligent eyes and an alert determined posture stands alone in the foreground under the stone arcades of the main plaza, calm determined expression facing the camera, no other characters, no crowd; UNESCO World Heritage medieval Spanish old town in 3D cartoon style, narrow cobblestone streets, whitewashed facades with stone-framed windows, medieval stone towers above red-tiled roofs, stone arcades of the main plaza, vibrant saturated colors, warm golden hour glow; natural human body proportions, fur-covered human limbs, canine heads sitting naturally on human shoulders, every body below the neck is 100 percent human anatomy; warm golden hour light"
Write-Host ("[E5] Log: " + $log)
& py $scripto --modo imagen --flujo sdxl_ipadapter_e5_api.json --prompt $prompt --salida "assets/frames/escena_01_anclaje_ipadapter_e5.png" --timeout 900 2>&1 | Tee-Object -FilePath $log
$ok = Test-Path (Join-Path $raiz "assets\frames\escena_01_anclaje_ipadapter_e5.png")
if ($ok) { Write-Host "[E5] Resultado frame: GENERADO OK" } else { Write-Host "[E5] Resultado frame: FALLO - revisar log" }
Read-Host "Pulsa ENTER para cerrar"
