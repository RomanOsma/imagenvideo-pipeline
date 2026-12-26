# Experimento B1 del anclaje Fase 3 (bootstrap por escena exitosa):
# flujo IPAdapter identico a E4/E5 pero con la referencia
# bootstrap_01_rajar_plaza.png (frame FLUX de texto APROBADO por el
# director 26-dic, que integra personaje + plaza) y el prompt
# COMPLETO de la escena E1 del guion 002 (6 personajes + multitud).
# Hipotesis: una referencia que ya contiene lugar y personaje enseua
# ambos a la vez y evita el sangrado de E5 sobre los edificios.
$ErrorActionPreference = "Continue"
$raiz = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $raiz
$scripto = Join-Path $raiz ".opencode\skills\comfy-artista\generar_comfy.py"
$logDir = Join-Path $raiz "logs"
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }
$log = Join-Path $logDir ("anclaje_bootstrap_e1_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".log")
$prompt = '3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, stylized friendly character bodies, breed-accurate canine heads, warm lighting: a cartoon human runner with the head of a lean scruffy black-and-white border collie with sharp intelligent eyes and an alert determined posture stands at the back of the starting line, a cartoon human runner with the head of a slender fawn greyhound with elegant long legs and tense lean muscle, sleek athletic build stretches his legs beside him, a cartoon human runner with the head of a blue-eyed siberian husky with white and grey fur and a thick mane, mischievous playful grin sits casually against an arcade column, a cartoon human character with the head of a tricolor beagle with floppy ears and a curious nose, sniffing the ground eagerly crouches near the line, a cartoon human character with the head of a small wiry white jack russell terrier with brown patches and an energetic lively posture jumps excitedly cheering, and in the middle of the line a cartoon human runner with the head of a massive dark english mastiff with a broad chest, heavy jowls and a scarred eyebrow, arrogant imposing stance towers over everyone; a joyful cartoon crowd of townspeople strikes joyful exaggerated poses laughing and pointing at the small underdog; UNESCO World Heritage medieval Spanish old town in 3D cartoon style, narrow cobblestone streets, whitewashed facades with stone-framed windows, stone palace-fortress facades with heraldic shields, medieval stone towers above red-tiled roofs, stone arcades of the main plaza, vibrant saturated colors, warm golden hour glow; the medieval stone Torre de Bujaco tower rising in the background; natural human body proportions, fur-covered human limbs, canine heads sitting naturally on human shoulders, every body below the neck is 100 percent human anatomy; warm golden hour light'
Write-Host ("[B1] Log: " + $log)
& py $scripto --modo imagen --flujo sdxl_ipadapter_bootstrap_e1_api.json --prompt $prompt --salida "assets/frames/escena_01_anclaje_bootstrap.png" --timeout 900 2>&1 | Tee-Object -FilePath $log
$ok = Test-Path (Join-Path $raiz "assets\frames\escena_01_anclaje_bootstrap.png")
if ($ok) { Write-Host "[B1] Resultado: GENERADO OK" } else { Write-Host "[B1] Resultado: FALLO - revisar log" }
Read-Host "Pulsa ENTER para cerrar"
