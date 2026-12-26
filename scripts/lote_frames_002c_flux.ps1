# ==============================================================
#  lote_frames_002c_flux.ps1 - LOS 6 FRAMES DE ESCENA del guion
#  002 "La Carrera de la Ciudad Monumental" (Caceres) con
#  FLUX.1 Schnell SOLO DE TEXTO (sin IPAdapter, sin ancla img2img).
#
#  Decision del director (26-dic, tras el veredicto MIXTO de B1):
#  el anclaje IPAdapter queda CERRADO (5/5 fallos + B1 deformo a
#  los perros). El frame bootstrap de un solo personaje con FLUX
#  de texto fue aprobado como "casi perfecto", asi que los 6
#  frames de escena se generan con FLUX de texto puro.
#
#  Anti-deriva: los 6 prompts se leen VERBATIM del guion aprobado
#  (guiones/guion_002_la_carrera_ciudad_monumental.md, bloques
#  "- Prompt (EN)") en tiempo de ejecucion; nada copiado a mano.
#  Se les anade el sufijo de anatomia/render 3D del lote 002b.
#
#  Motor: flux_api.json (FLUX.1 Schnell, ~20-25 s por imagen).
#  Solo la ultima tarea rearranca Strata.
#
#  Lanzar en ventana INDEPENDIENTE (Strata se detiene ~3-5 min):
#    Start-Process cmd.exe -ArgumentList '/c', 'timeout /t 30 /nobreak & powershell -ExecutionPolicy Bypass -File scripts\lote_frames_002c_flux.ps1'
# ==============================================================

$ErrorActionPreference = "Continue"

$raiz = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $raiz   # generar_comfy.py resuelve flujos/ y assets/ relativas al CWD

$scripto = Join-Path $raiz ".opencode\skills\comfy-artista\generar_comfy.py"
$logDir  = Join-Path $raiz "logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $raiz "assets\frames") | Out-Null
$log     = Join-Path $logDir ("lote_frames_002c_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".log")

function Escribir-Log {
    param([string]$msg)
    $line = "[{0:HH:mm:ss}] {1}" -f (Get-Date), $msg
    Write-Host $line
    Add-Content -Path $log -Value $line -Encoding ASCII
}

# --------------------------------------------------------------
#  Backup de los nombres canonicos existentes (antes de sobrescribir)
# --------------------------------------------------------------
$bakDir = Join-Path $raiz "assets\frames\v1"
$existentes = @(Get-ChildItem (Join-Path $raiz "assets\frames") -Filter "escena_*.png" -ErrorAction SilentlyContinue)
if ($existentes.Count -gt 0 -and -not (Test-Path $bakDir)) {
    New-Item -ItemType Directory -Force -Path $bakDir | Out-Null
    foreach ($f in $existentes) { Copy-Item $f.FullName $bakDir -ErrorAction SilentlyContinue }
    Escribir-Log "Backup de escena_*.png guardado en assets\frames\v1\"
}

# --------------------------------------------------------------
#  Sufijo de correccion (anatomia + render 3D), mismo que 002b
# --------------------------------------------------------------
$sufijo = ', fully rendered 3D cartoon style with polished Pixar CGI shading, anatomically perfect character bodies, correct two-arm two-leg five-finger human anatomy under every canine head, single clean set of limbs per character, soft volumetric lighting'

# --------------------------------------------------------------
#  Extraction VERBATIM de los 6 prompts del guion aprobado
# --------------------------------------------------------------
$guion = Join-Path $raiz "guiones\guion_002_la_carrera_ciudad_monumental.md"
if (-not (Test-Path $guion)) {
    Escribir-Log "[ERROR] Falta el guion $guion."
    exit 1
}
$prompts = @()
foreach ($linea in (Get-Content $guion -Encoding UTF8)) {
    if ($linea -match '^- Prompt \(EN\):\s*`(.+)`\s*$') { $prompts += $Matches[1] }
}
if ($prompts.Count -ne 6) {
    Escribir-Log "[ERROR] Se esperaban 6 prompts en el guion y se encontraron $($prompts.Count). Aborta."
    exit 1
}
Escribir-Log "Prompts extraidos del guion: $($prompts.Count)/6 (verbatim)."

# --------------------------------------------------------------
#  LISTA DE TAREAS (6 frames; solo la ultima rearranca Strata)
# --------------------------------------------------------------
$nombres = @(
    "escena_01_plaza_mayor.png",
    "escena_02_allejo_calculo.png",
    "escena_03_arranque_calle.png",
    "escena_04_atajo_allejo.png",
    "escena_05_arco_estrella.png",
    "escena_06_victoria_plaza.png"
)
$tareas = @()
for ($i = 0; $i -lt 6; $i++) {
    $tareas += @{ prompt = ($prompts[$i] + $sufijo); salida = "assets\frames\" + $nombres[$i] }
}

if (-not (Get-Command py -ErrorAction SilentlyContinue)) {
    Escribir-Log "[ERROR] El launcher 'py' no esta en el PATH."
    exit 1
}
if (-not (Test-Path $scripto)) {
    Escribir-Log "[ERROR] No existe $scripto."
    exit 1
}
if (-not (Test-Path (Join-Path $raiz "flujos\flux_api.json"))) {
    Escribir-Log "[ERROR] Falta el flujo flujos\flux_api.json."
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
#  Ejecucion del lote (FLUX de texto: sin imagen de ancla)
# --------------------------------------------------------------
Escribir-Log "=== LOTE DE FRAMES 002c (FLUX texto) iniciado $(Get-Date -Format 'dddd dd/MM/yyyy HH:mm') ==="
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
    Escribir-Log "--- Frame $n/$total -> $($t.salida) (FLUX texto, sin ancla) ---"
    $inicio = Get-Date
    $pyArgs = @("-u", $scripto, "--modo", "imagen", "--flujo", "flux_api.json", "--prompt", $t.prompt, "--salida", $t.salida)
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
Escribir-Log "=== LOTE DE FRAMES 002c FINALIZADO $(Get-Date -Format 'HH:mm') ==="
