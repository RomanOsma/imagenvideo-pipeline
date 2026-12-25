# ==============================================================
#  lote_fichas.ps1 - Fase 2 del piloto "La Carrera de la Ciudad
#  Monumental": 7 fichas FLUX (6 turnarounds de personaje + 1
#  localizacion LOC-C1 Caceres) en estilo v4 cartoon Pixar.
#
#  Lanzar en ventana INDEPENDIENTE (Strata se detiene ~3 min):
#    Start-Process cmd.exe -ArgumentList '/c', 'timeout /t 30 /nobreak & powershell -ExecutionPolicy Bypass -File lote_fichas.ps1'
#
#  El script se auto-localiza a la raiz del proyecto.
# ==============================================================

$ErrorActionPreference = "Continue"

$raiz = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $raiz   # generar_comfy.py resuelve flujos/ y assets/ relativas al CWD

$scripto = Join-Path $raiz ".opencode\skills\comfy-artista\generar_comfy.py"
$logDir  = Join-Path $raiz "logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $raiz "assets\fichas") | Out-Null
$log     = Join-Path $logDir ("lote_fichas_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".log")

function Escribir-Log {
    param([string]$msg)
    $line = "[{0:HH:mm:ss}] {1}" -f (Get-Date), $msg
    Write-Host $line
    Add-Content -Path $log -Value $line -Encoding UTF8
}

# --------------------------------------------------------------
#  Linea de estilo v4 (ficha de personaje) y prompt de turnaround
# --------------------------------------------------------------
$ESTILO_FICHA = "3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, stylized friendly character bodies, breed-accurate canine heads, warm lighting"
$PROP = "fur-covered human limbs, natural human body proportions, canine head sitting naturally on human shoulders, every body below the neck is 100 percent human anatomy"

function Prompt-Ficha($firma) {
    return ($ESTILO_FICHA + ": character model sheet turnaround, four views side by side of the same cartoon human character with the head of " + $firma + ": front view, side view, three-quarter view and back view, standing upright neutral pose, breed-accurate fur texture on every limb, " + $PROP + ", clean neutral light gray background, soft warm studio lighting")
}

# --------------------------------------------------------------
#  LISTA DE TAREAS (7 fichas; solo la ultima rearranca Strata)
# --------------------------------------------------------------
$tareas = @(
    @{ prompt = (Prompt-Ficha "a lean scruffy black-and-white border collie with sharp intelligent eyes and an alert determined posture"); salida = "assets\fichas\ficha_01_rajar.png" },
    @{ prompt = (Prompt-Ficha "a massive dark english mastiff with a broad chest, heavy jowls and a scarred eyebrow, arrogant imposing stance"); salida = "assets\fichas\ficha_02_granate.png" },
    @{ prompt = (Prompt-Ficha "a slender fawn greyhound with elegant long legs and tense lean muscle, sleek athletic build"); salida = "assets\fichas\ficha_03_flecha.png" },
    @{ prompt = (Prompt-Ficha "a blue-eyed siberian husky with white and grey fur and a thick mane, mischievous playful grin"); salida = "assets\fichas\ficha_04_boreal.png" },
    @{ prompt = (Prompt-Ficha "a tricolor beagle with floppy ears and a curious nose, sniffing the ground eagerly"); salida = "assets\fichas\ficha_05_manchas.png" },
    @{ prompt = (Prompt-Ficha "a small wiry white jack russell terrier with brown patches and an energetic lively posture"); salida = "assets\fichas\ficha_06_chispas.png" },
    @{ prompt = ("3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, warm lighting: establishing location model sheet of the UNESCO World Heritage medieval Spanish old town of Caceres Spain, wide layout showing the stone arcades of the main plaza with the medieval Torre de Bujaco stone tower rising behind it, narrow cobblestone streets lined with whitewashed facades and stone-framed windows, stone palace-fortress facades with heraldic shields, medieval stone towers above red-tiled roofs, a Gothic stone archway with heraldic carvings, warm golden hour glow, vibrant saturated colors, clean composition, no people"); salida = "assets\fichas\loc_c1_caceres.png" }
)

if (-not (Get-Command py -ErrorAction SilentlyContinue)) {
    Escribir-Log "[ERROR] El launcher 'py' no esta en el PATH."
    Read-Host "Presiona Enter para salir"
    exit 1
}
if (-not (Test-Path $scripto)) {
    Escribir-Log "[ERROR] No existe $scripto."
    Read-Host "Presiona Enter para salir"
    exit 1
}

# Pre-check de ComfyUI antes de tocar la VRAM
try {
    Invoke-WebRequest -Uri "http://127.0.0.1:8188/system_stats" -UseBasicParsing -TimeoutSec 5 | Out-Null
} catch {
    Escribir-Log "[ERROR] ComfyUI no responde en el puerto 8188. Abre ComfyUI Desktop y vuelve a lanzar."
    Read-Host "Presiona Enter para salir"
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
Escribir-Log "=== LOTE DE FICHAS iniciado $(Get-Date -Format 'dddd dd/MM/yyyy HH:mm') ==="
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
    Escribir-Log "--- Ficha $n/$total -> $($t.salida) ---"
    $inicio = Get-Date
    $pyArgs = @("-u", $scripto, "--modo", "imagen", "--prompt", $t.prompt, "--salida", $t.salida)
    if ($n -lt $total) { $pyArgs += "--no-rearrancar-strata" }
    & py @pyArgs 2>&1 | ForEach-Object { Escribir-Log ("[ficha $n] " + $_) }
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
Escribir-Log "RESUMEN: $ok OK / $fail ERROR de $total fichas."
foreach ($r in $resultados) { Escribir-Log $r }
foreach ($t in $tareas) {
    if (Test-Path $t.salida) {
        $f = Get-Item $t.salida
        Escribir-Log ("  Generado: " + $f.Name + " (" + [math]::Round($f.Length / 1KB, 0) + " KB)")
    }
}
Escribir-Log "Verificacion final de Strata..."
Reparar-Strata | Out-Null
Escribir-Log "=== LOTE DE FICHAS FINALIZADO $(Get-Date -Format 'HH:mm') === Puedes cerrar esta ventana."
Read-Host "Presiona Enter para salir"
