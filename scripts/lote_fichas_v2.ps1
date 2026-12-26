# ==============================================================
#  lote_fichas_v2.ps1 - Opcion A de la puerta de la Fase 3:
#  redisenar las 6 fichas de personaje como RETRATOS DE CABEZA
#  GRANDE (cara bien visible, menos cuerpo) para que IPAdapter-plus
#  transmita mejor la identidad. Estilo v4 cartoon Pixar.
#  Las fichas v1 (turnaround completo) se respaldaron en
#  assets\fichas\v1_turnaround\ antes de sobrescribir.
#
#  Lanzar en ventana INDEPENDIENTE (Strata se detiene ~3 min):
#    (con el CWD en la raiz del proyecto:)
#    Start-Process cmd.exe -ArgumentList '/c', 'timeout /t 30 /nobreak & powershell -ExecutionPolicy Bypass -File scripts\lote_fichas_v2.ps1'
#
#  El script se auto-localiza a la raiz del proyecto.
# ==============================================================

$ErrorActionPreference = "Continue"

$raiz = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $raiz   # generar_comfy.py resuelve flujos/ y assets/ relativas al CWD

$scripto = Join-Path $raiz ".opencode\skills\comfy-artista\generar_comfy.py"
$logDir  = Join-Path $raiz "logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $raiz "assets\fichas") | Out-Null
$log     = Join-Path $logDir ("lote_fichas_v2_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".log")

function Escribir-Log {
    param([string]$msg)
    $line = "[{0:HH:mm:ss}] {1}" -f (Get-Date), $msg
    Write-Host $line
    Add-Content -Path $log -Value $line -Encoding UTF8
}

# --------------------------------------------------------------
#  Linea de estilo v4 y formula del retrato de cabeza grande
# --------------------------------------------------------------
$ESTILO_V4 = "3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, warm lighting"
$RETRATO  = "character identity portrait, large head portrait, head and face filling most of the frame, head and shoulders only on a human body, breed-accurate canine head sitting naturally on human shoulders, detailed fur texture on the face, expressive eyes, clear muzzle and ears, neutral upright posture"

function Prompt-Retrato($firma) {
    return ($ESTILO_V4 + ": " + $RETRATO + ", the head of " + $firma + ", clean neutral light gray background, soft warm studio lighting")
}

# --------------------------------------------------------------
#  LISTA DE TAREAS (6 retratos; solo la ultima rearranca Strata)
# --------------------------------------------------------------
$tareas = @(
    @{ prompt = (Prompt-Retrato "a lean scruffy black-and-white border collie with sharp intelligent eyes and an alert determined posture"); salida = "assets\fichas\ficha_01_rajar.png" },
    @{ prompt = (Prompt-Retrato "a massive dark english mastiff with a broad chest, heavy jowls and a scarred eyebrow, arrogant imposing stance"); salida = "assets\fichas\ficha_02_granate.png" },
    @{ prompt = (Prompt-Retrato "a slender fawn greyhound with elegant long legs and tense lean muscle, sleek athletic build"); salida = "assets\fichas\ficha_03_flecha.png" },
    @{ prompt = (Prompt-Retrato "a blue-eyed siberian husky with white and grey fur and a thick mane, mischievous playful grin"); salida = "assets\fichas\ficha_04_boreal.png" },
    @{ prompt = (Prompt-Retrato "a tricolor beagle with floppy ears and a curious nose, sniffing the ground eagerly"); salida = "assets\fichas\ficha_05_manchas.png" },
    @{ prompt = (Prompt-Retrato "a small wiry white jack russell terrier with brown patches and an energetic lively posture"); salida = "assets\fichas\ficha_06_chispas.png" }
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
Escribir-Log "=== LOTE DE FICHAS V2 (retratos de cabeza grande) iniciado $(Get-Date -Format 'dddd dd/MM/yyyy HH:mm') ==="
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
    Escribir-Log "--- Retrato $n/$total -> $($t.salida) ---"
    $inicio = Get-Date
    $pyArgs = @("-u", $scripto, "--modo", "imagen", "--prompt", $t.prompt, "--salida", $t.salida)
    if ($n -lt $total) { $pyArgs += "--no-rearrancar-strata" }
    & py @pyArgs 2>&1 | ForEach-Object { Escribir-Log ("[retrato $n] " + $_) }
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
Escribir-Log "RESUMEN: $ok OK / $fail ERROR de $total retratos."
foreach ($r in $resultados) { Escribir-Log $r }
foreach ($t in $tareas) {
    if (Test-Path $t.salida) {
        $f = Get-Item $t.salida
        Escribir-Log ("  Generado: " + $f.Name + " (" + [math]::Round($f.Length / 1KB, 0) + " KB)")
    }
}
Escribir-Log "Verificacion final de Strata..."
Reparar-Strata | Out-Null
Escribir-Log "=== LOTE DE FICHAS V2 FINALIZADO $(Get-Date -Format 'HH:mm') === Puedes cerrar esta ventana."
Read-Host "Presiona Enter para salir"
