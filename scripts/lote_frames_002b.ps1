# ==============================================================
#  lote_frames_002b.ps1 - BUCLE DE CORRECCION de la Fase 3 del
#  guion 002 "La Carrera de la Ciudad Monumental" (Caceres).
#
#  Veredicto del director (26-dic ~02:00): los frames anclados a
#  las refs cartoon 2D (image_e58b362a / image_15ad64e4) salieron
#  "demasiado dibujo" plano; el unico con estilo OK fue el 00006,
#  anclado a la ficha LOC-C1 v2 (cartoon 3D Pixar), pero con fallos
#  de generacion en el cuerpo del personaje.
#
#  Correccion aprobada por el usuario (opcion 1, 26-dic ~02:30):
#    - LOS 6 frames se reanclan a assets\lugares\loc_c1_caceres.png
#      (ficha v2, estilo cartoon 3D Pixar que produjo el 00006 OK).
#    - Sufijo de refuerzo de anatomia y render 3D anadido a los 6
#      prompts (variable $sufijo) para arreglar el cuerpo.
#    - Los prompts de escena siguen siendo los del guion 002
#      verbatim, mas el sufijo de correccion.
#    - Los frames v1 se respaldan en assets\frames\v1\ antes de
#      sobrescribir los nombres canonicos.
#
#  Motor: sdxl_frames_api.json (img2img denoise 0.8, SIN cambios).
#  Lanzado DESATADO por el programador de tareas de Windows
#  (schtasks, patron confirmado 26-dic): Strata se detiene al
#  inicio y se rearranca al final del lote.
# ==============================================================

$ErrorActionPreference = "Continue"

$raiz = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $raiz   # generar_comfy.py resuelve flujos/ y assets/ relativas al CWD

$scripto = Join-Path $raiz ".opencode\skills\comfy-artista\generar_comfy.py"
$logDir  = Join-Path $raiz "logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $raiz "assets\frames") | Out-Null
$log     = Join-Path $logDir ("lote_frames_002b_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".log")

function Escribir-Log {
    param([string]$msg)
    $line = "[{0:HH:mm:ss}] {1}" -f (Get-Date), $msg
    Write-Host $line
    Add-Content -Path $log -Value $line -Encoding ASCII
}

# --------------------------------------------------------------
#  Backup de los frames v1 (antes de sobrescribir)
# --------------------------------------------------------------
$bakDir = Join-Path $raiz "assets\frames\v1"
$framesActuales = @(Get-ChildItem (Join-Path $raiz "assets\frames") -Filter *.png -ErrorAction SilentlyContinue)
if ($framesActuales.Count -gt 0 -and -not (Test-Path $bakDir)) {
    New-Item -ItemType Directory -Force -Path $bakDir | Out-Null
    foreach ($f in $framesActuales) { Copy-Item $f.FullName $bakDir -ErrorAction SilentlyContinue }
    Escribir-Log "Backup de los frames v1 guardado en assets\frames\v1\"
}

# --------------------------------------------------------------
#  Sufijo de correccion (anatomia + render 3D) para los 6 prompts
# --------------------------------------------------------------
$sufijo = ', fully rendered 3D cartoon style with polished Pixar CGI shading, anatomically perfect character bodies, correct two-arm two-leg five-finger human anatomy under every canine head, single clean set of limbs per character, soft volumetric lighting'

# --------------------------------------------------------------
#  LISTA DE TAREAS (6 frames; solo la ultima rearranca Strata)
# --------------------------------------------------------------
$tareas = @(
    @{ prompt = ('3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, stylized friendly character bodies, breed-accurate canine heads, warm lighting: a cartoon human runner with the head of a lean scruffy black-and-white border collie with sharp intelligent eyes and an alert determined posture stands at the back of the starting line, a cartoon human runner with the head of a slender fawn greyhound with elegant long legs and tense lean muscle, sleek athletic build stretches his legs beside him, a cartoon human runner with the head of a blue-eyed siberian husky with white and grey fur and a thick mane, mischievous playful grin sits casually against an arcade column, a cartoon human character with the head of a tricolor beagle with floppy ears and a curious nose, sniffing the ground eagerly crouches near the line, a cartoon human character with the head of a small wiry white jack russell terrier with brown patches and an energetic lively posture jumps excitedly cheering, and in the middle of the line a cartoon human runner with the head of a massive dark english mastiff with a broad chest, heavy jowls and a scarred eyebrow, arrogant imposing stance towers over everyone; a joyful cartoon crowd of townspeople strikes joyful exaggerated poses laughing and pointing at the small underdog; UNESCO World Heritage medieval Spanish old town in 3D cartoon style, narrow cobblestone streets, whitewashed facades with stone-framed windows, stone palace-fortress facades with heraldic shields, medieval stone towers above red-tiled roofs, stone arcades of the main plaza, vibrant saturated colors, warm golden hour glow; the medieval stone Torre de Bujaco tower rising in the background; natural human body proportions, fur-covered human limbs, canine heads sitting naturally on human shoulders, every body below the neck is 100 percent human anatomy; warm golden hour light' + $sufijo); imagen = "assets\lugares\loc_c1_caceres.png"; salida = "assets\frames\escena_01_plaza_mayor.png" },
    @{ prompt = ('3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, stylized friendly character bodies, breed-accurate canine heads, warm lighting: a cartoon human runner with the head of a lean scruffy black-and-white border collie with sharp intelligent eyes and an alert determined posture narrows his eyes and tilts his head, studying a narrow alley between two stone palace-fortress facades with heraldic shields, calculating the shortcut; a cartoon human runner with the head of a massive dark english mastiff with a broad chest, heavy jowls and a scarred eyebrow, arrogant imposing stance sneers mockingly with crossed arms looking down at the small collie; a cartoon human character with the head of a small wiry white jack russell terrier with brown patches and an energetic lively posture hops close to the collie whispering excitedly; UNESCO World Heritage medieval Spanish old town in 3D cartoon style, narrow cobblestone streets, whitewashed facades with stone-framed windows, stone palace-fortress facades with heraldic shields, medieval stone towers above red-tiled roofs, stone arcades of the main plaza, vibrant saturated colors, warm golden hour glow; natural human body proportions, fur-covered human limbs, canine heads sitting naturally on human shoulders, every body below the neck is 100 percent human anatomy; warm golden hour light' + $sufijo); imagen = "assets\lugares\loc_c1_caceres.png"; salida = "assets\frames\escena_02_allejo_calculo.png" },
    @{ prompt = ('3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, stylized friendly character bodies, breed-accurate canine heads, warm lighting: dynamic tracking shot with motion blur: a cartoon human runner with the head of a slender fawn greyhound with elegant long legs and tense lean muscle, sleek athletic build sprints at full speed down the narrow cobblestone street with exaggerated cartoon motion, legs stretched long; a cartoon human runner with the head of a blue-eyed siberian husky with white and grey fur and a thick mane, mischievous playful grin follows closely behind with a playful leap; a cartoon human runner with the head of a massive dark english mastiff with a broad chest, heavy jowls and a scarred eyebrow, arrogant imposing stance lumbers slowly behind, heavy and stubborn; a joyful cartoon crowd of townspeople cheers from the stone arcades in joyful exaggerated poses; UNESCO World Heritage medieval Spanish old town in 3D cartoon style, narrow cobblestone streets, whitewashed facades with stone-framed windows, stone palace-fortress facades with heraldic shields, medieval stone towers above red-tiled roofs, stone arcades of the main plaza, vibrant saturated colors, warm golden hour glow; the mouth of the narrow alley between the stone palaces visible ahead; natural human body proportions, fur-covered human limbs, canine heads sitting naturally on human shoulders, every body below the neck is 100 percent human anatomy; warm golden hour light' + $sufijo); imagen = "assets\lugares\loc_c1_caceres.png"; salida = "assets\frames\escena_03_arranque_calle.png" },
    @{ prompt = ('3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, stylized friendly character bodies, breed-accurate canine heads, warm lighting: a cartoon human runner with the head of a lean scruffy black-and-white border collie with sharp intelligent eyes and an alert determined posture slips sideways through the narrow alley between two stone palace-fortress facades with heraldic shields, squeezing past a stone doorframe with exaggerated cartoon agility, dust motes swirling in the golden light shafts; a cartoon human character with the head of a tricolor beagle with floppy ears and a curious nose, sniffing the ground eagerly trots at the alley entrance nose to the ground tracking the shortcut, ears flapping; UNESCO World Heritage medieval Spanish old town in 3D cartoon style, narrow cobblestone streets, whitewashed facades with stone-framed windows, stone palace-fortress facades with heraldic shields, medieval stone towers above red-tiled roofs, stone arcades of the main plaza, vibrant saturated colors, warm golden hour glow; warm golden light shafts through the narrow alley, cobblestone walls, cozy cluttered cartoon details; natural human body proportions, fur-covered human limbs, canine heads sitting naturally on human shoulders, every body below the neck is 100 percent human anatomy; warm golden hour light' + $sufijo); imagen = "assets\lugares\loc_c1_caceres.png"; salida = "assets\frames\escena_04_atajo_allejo.png" },
    @{ prompt = ('3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, stylized friendly character bodies, breed-accurate canine heads, warm lighting: dynamic tracking shot with motion blur: a cartoon human runner with the head of a lean scruffy black-and-white border collie with sharp intelligent eyes and an alert determined posture sprints with exaggerated cartoon motion past the Gothic stone archway with heraldic carvings, closing the gap on the giant ahead; a cartoon human runner with the head of a massive dark english mastiff with a broad chest, heavy jowls and a scarred eyebrow, arrogant imposing stance staggers ahead slowing down, jowls bouncing, shocked expression as the small collie surges past him; a joyful cartoon crowd of townspeople erupts in joyful exaggerated poses cheering from the plaza; UNESCO World Heritage medieval Spanish old town in 3D cartoon style, narrow cobblestone streets, whitewashed facades with stone-framed windows, stone palace-fortress facades with heraldic shields, medieval stone towers above red-tiled roofs, stone arcades of the main plaza, vibrant saturated colors, warm golden hour glow; the Gothic stone archway with heraldic carvings framing the action; natural human body proportions, fur-covered human limbs, canine heads sitting naturally on human shoulders, every body below the neck is 100 percent human anatomy; warm golden hour light' + $sufijo); imagen = "assets\lugares\loc_c1_caceres.png"; salida = "assets\frames\escena_05_arco_estrella.png" },
    @{ prompt = ('3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, stylized friendly character bodies, breed-accurate canine heads, warm lighting: the small winner leaps into the air with exaggerated cartoon joy arms raised: a cartoon human runner with the head of a lean scruffy black-and-white border collie with sharp intelligent eyes and an alert determined posture leaps triumphantly; the giant stands humbled behind him: a cartoon human runner with the head of a massive dark english mastiff with a broad chest, heavy jowls and a scarred eyebrow, arrogant imposing stance now deflated, jowls sagging, eyes wide in disbelief; the elegant runner finishes tired but dignified: a cartoon human runner with the head of a slender fawn greyhound with elegant long legs and tense lean muscle, sleek athletic build stretches exhausted at the finish; the wildcard grins and points at the plaza issuing a challenge: a cartoon human runner with the head of a blue-eyed siberian husky with white and grey fur and a thick mane, mischievous playful grin grins widely pointing toward the stone arcades of the main plaza; a cartoon human character with the head of a tricolor beagle with floppy ears and a curious nose, sniffing the ground eagerly sniffs a small ribbon with curiosity; a cartoon human character with the head of a small wiry white jack russell terrier with brown patches and an energetic lively posture jumps wildly cheering; a joyful cartoon crowd strikes joyful exaggerated poses waving colorful bunting flags; UNESCO World Heritage medieval Spanish old town in 3D cartoon style, narrow cobblestone streets, whitewashed facades with stone-framed windows, stone palace-fortress facades with heraldic shields, medieval stone towers above red-tiled roofs, stone arcades of the main plaza, vibrant saturated colors, warm golden hour glow; stone arcades of the main plaza framing the celebration; natural human body proportions, fur-covered human limbs, canine heads sitting naturally on human shoulders, every body below the neck is 100 percent human anatomy; warm golden hour light' + $sufijo); imagen = "assets\lugares\loc_c1_caceres.png"; salida = "assets\frames\escena_06_victoria_plaza.png" }
)

if (-not (Get-Command py -ErrorAction SilentlyContinue)) {
    Escribir-Log "[ERROR] El launcher 'py' no esta en el PATH."
    exit 1
}
if (-not (Test-Path $scripto)) {
    Escribir-Log "[ERROR] No existe $scripto."
    exit 1
}

# Pre-check de ComfyUI antes de tocar la VRAM
try {
    Invoke-WebRequest -Uri "http://127.0.0.1:8188/system_stats" -UseBasicParsing -TimeoutSec 5 | Out-Null
} catch {
    Escribir-Log "[ERROR] ComfyUI no responde en el puerto 8188. Abre ComfyUI Desktop y vuelve a lanzar."
    exit 1
}

# --------------------------------------------------------------
#  Reparacion de Strata (idempotente, al final)
# --------------------------------------------------------------
function Reparar-Strata {
    param([int]$espera_seg = 150)
    try {
        Invoke-WebRequest -Uri "http://127.0.0.1:8080" -UseBasicParsing -TimeoutSec 3 | Out-Null
        Escribir-Log "Strata responde en el puerto 8080; nada que reparar."
        return $true
    } catch { }
    Escribir-Log "Strata NO responde. Liberando VRAM y rearrancando (64K)..."
    & lms unload --all 2>&1 | Out-Null
    try {
        Invoke-WebRequest -Uri "http://127.0.0.1:8188/free" -Method Post `
            -Body '{"unload_models": true, "free_memory": true}' `
            -ContentType "application/json" -UseBasicParsing -TimeoutSec 5 | Out-Null
    } catch { }
    Start-Sleep -Seconds 5
    Start-Process -FilePath "cmd.exe" `
        -ArgumentList "/c strata launch --model compact --family qwen4-35b-a3b --context 64k --access local --port 8080 --restart" `
        -WindowStyle Hidden
    $intentos = [math]::Ceiling($espera_seg / 2)
    for ($i = 0; $i -lt $intentos; $i++) {
        Start-Sleep -Seconds 2
        try {
            Invoke-WebRequest -Uri "http://127.0.0.1:8080" -UseBasicParsing -TimeoutSec 2 | Out-Null
            Escribir-Log "[OK] Strata listo y respondiendo en el puerto 8080."
            return $true
        } catch { }
    }
    Escribir-Log "[ERROR] Strata no respondio tras $espera_seg s. Revisa el servicio manualmente."
    return $false
}

# --------------------------------------------------------------
#  Ejecucion del lote
# --------------------------------------------------------------
Escribir-Log "=== LOTE DE FRAMES 002b iniciado $(Get-Date -Format 'dddd dd/MM/yyyy HH:mm') ==="
Escribir-Log "Log: $log"
$ok = 0; $fail = 0; $resultados = @()
$total = $tareas.Count

for ($i = 0; $i -lt $total; $i++) {
    $t = $tareas[$i]
    $n = $i + 1
    try {
        Invoke-WebRequest -Uri "http://127.0.0.1:8188/system_stats" -UseBasicParsing -TimeoutSec 5 | Out-Null
    } catch {
        Escribir-Log "[ERROR] ComfyUI dejo de responder; se abortan las $($total - $n + 1) tareas restantes."
        break
    }
    Escribir-Log "--- Frame $n/$total -> $($t.salida) (ancla: $($t.imagen)) ---"
    if (-not (Test-Path $t.imagen)) {
        Escribir-Log "[ERROR] Falta la imagen de ancla $($t.imagen); se marca SKIP."
        $resultados += "[SKIP]  $($t.salida)  (sin ancla)"
        continue
    }
    $inicio = Get-Date
    $pyArgs = @("-u", $scripto, "--modo", "imagen", "--flujo", "sdxl_frames_api.json", "--imagen", $t.imagen, "--prompt", $t.prompt, "--salida", $t.salida)
    if ($n -lt $total) { $pyArgs += "--no-rearrancar-strata" }
    & py @pyArgs 2>&1 | ForEach-Object { Escribir-Log ("[frame $n] " + $_) }
    $codigo = $LASTEXITCODE
    $duracion = (Get-Date) - $inicio
    if ($codigo -eq 0) {
        $ok++
        $resultados += "[OK]    $($t.salida)  (" + [math]::Round($duracion.TotalSeconds, 0) + " s)"
    } else {
        $fail++
        $resultados += "[ERROR] $($t.salida)  (exit $codigo)"
    }
}

# --------------------------------------------------------------
#  Resumen + devolucion del sistema a estado normal
# --------------------------------------------------------------
Escribir-Log "=================================================="
Escribir-Log "RESUMEN: $ok OK / $fail ERROR de $total frames."
foreach ($r in $resultados) { Escribir-Log $r }
foreach ($t in $tareas) {
    if (Test-Path $t.salida) {
        $f = Get-Item $t.salida
        Escribir-Log ("  Generado: " + $f.Name + " (" + [math]::Round($f.Length / 1KB, 0) + " KB)")
    }
}
Escribir-Log "Verificacion final de Strata..."
Reparar-Strata | Out-Null
Escribir-Log "=== LOTE DE FRAMES 002b FINALIZADO $(Get-Date -Format 'HH:mm') ==="