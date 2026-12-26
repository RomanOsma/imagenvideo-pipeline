# ==============================================================
#  lote_clips_002_ltx2.ps1 - CADENA DE 6 CLIPS LTX-2 del guion
#  002 "La Carrera de la Ciudad Monumental" (Caceres), FASE 4.
#
#  Encadenado por ULTIMO FRAME (regla anti-deriva del guion):
#    clip 1 entra con el frame FLUX aprobado escena_01_plaza_mayor.png
#    clip N (2-6) entra con el ultimo frame del clip N-1
#    tras cada clip se extrae su ultimo frame con
#    scripts/extraer_ultimo_frame.py (imageio + ffmpeg AV1, ya
#    verificado el 26-dic con un video de prueba).
#    El ultimo frame del clip 6 = imagen de portada candidata.
#
#  Anti-deriva: los 6 prompts de movimiento se leen VERBATIM del
#  guion aprobado (bloques "- Prompt (EN)") en tiempo de ejecucion.
#  El enhancer de prompt del flujo (nodo 320:328) esta APAGADO.
#
#  Motor: video_api.json (LTX-2.3 i2v, ~25-40 min por clip).
#  Duracion estimada del lote: 2,5 a 4 horas (Strata DETENIDO
#  todo ese tiempo; no se puede atender al usuario hasta el final).
#
#  Si un clip falla o la extraccion de su ultimo frame falla, la
#  cadena se ABORTA (el clip siguiente necesita ese frame) y se
#  pasa al resumen final con reparacion de Strata.
#
#  Lanzar en ventana INDEPENDIENTE (obligatorio el retardo de 30 s):
#    Start-Process cmd.exe -ArgumentList '/c', 'timeout /t 30 /nobreak & powershell -ExecutionPolicy Bypass -File scripts\lote_clips_002_ltx2.ps1'
# ==============================================================

$ErrorActionPreference = "Continue"

$raiz = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $raiz   # generar_comfy.py resuelve flujos/ y assets/ relativas al CWD

$scripto = Join-Path $raiz ".opencode\skills\comfy-artista\generar_comfy.py"
$extractor = Join-Path $raiz "scripts\extraer_ultimo_frame.py"
$logDir  = Join-Path $raiz "logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $raiz "assets\clips") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $raiz "assets\frames") | Out-Null
$log     = Join-Path $logDir ("lote_clips_002_ltx2_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".log")

function Escribir-Log {
    param([string]$msg)
    $line = "[{0:HH:mm:ss}] {1}" -f (Get-Date), $msg
    Write-Host $line
    Add-Content -Path $log -Value $line -Encoding ASCII
}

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
#  Nombres de clips y de frames de entrada de la cadena
# --------------------------------------------------------------
$nombresClips = @(
    "clip_01_e1_salida.mp4",
    "clip_02_e2_calculo.mp4",
    "clip_03_e3_arranque.mp4",
    "clip_04_e4_atajo.mp4",
    "clip_05_e5_climax.mp4",
    "clip_06_e6_victoria.mp4"
)
# Entrada del clip 1 = frame FLUX aprobado; entradas 2-6 = ultimo
# frame del clip anterior (las genera el extractor dentro del lote).
$entradas = @(
    "assets\frames\escena_01_plaza_mayor.png",
    "assets\frames\entrada_e2.png",
    "assets\frames\entrada_e3.png",
    "assets\frames\entrada_e4.png",
    "assets\frames\entrada_e5.png",
    "assets\frames\entrada_e6.png"
)
$portada = "assets\frames\portada_candidata.png"

# --------------------------------------------------------------
#  Validaciones previas
# --------------------------------------------------------------
if (-not (Get-Command py -ErrorAction SilentlyContinue)) {
    Escribir-Log "[ERROR] El launcher 'py' no esta en el PATH."
    exit 1
}
if (-not (Test-Path $scripto)) {
    Escribir-Log "[ERROR] No existe $scripto."
    exit 1
}
if (-not (Test-Path $extractor)) {
    Escribir-Log "[ERROR] No existe el extractor $extractor."
    exit 1
}
if (-not (Test-Path (Join-Path $raiz "flujos\video_api.json"))) {
    Escribir-Log "[ERROR] Falta el flujo flujos\video_api.json."
    exit 1
}
if (-not (Test-Path (Join-Path $raiz $entradas[0]))) {
    Escribir-Log "[ERROR] Falta el frame de entrada del clip 1: $($entradas[0]). Sin el no hay cadena."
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
#  Ejecucion de la cadena (6 clips LTX-2 i2v)
# --------------------------------------------------------------
Escribir-Log "=== CADENA DE CLIPS 002 (LTX-2 i2v, encadenada por ultimo frame) iniciada $(Get-Date -Format 'dddd dd/MM/yyyy HH:mm') ==="
Escribir-Log "Log: $log"
Escribir-Log "Duracion estimada: 2,5 a 4 horas. Strata queda DETENIDO durante todo el lote."

$ok = 0; $fail = 0; $resultados = @()
$total = 6
$cadenaRota = $false

for ($i = 0; $i -lt $total; $i++) {
    if ($cadenaRota) { break }

    $n = $i + 1
    $clip = "assets\clips\" + $nombresClips[$i]
    $entrada = $entradas[$i]

    # Cada clip exige ComfyUI vivo; si cae, abortamos la cadena
    try {
        Invoke-WebRequest -Uri "http://127.0.0.1:8188/system_stats" -UseBasicParsing -TimeoutSec 5 | Out-Null
    } catch {
        Escribir-Log "[ERROR] ComfyUI dejo de responder; se aborta la cadena (quedan $($total - $n + 1) clips)."
        break
    }

    Escribir-Log "--- Clip $n/$total [$($nombresClips[$i])] entrada=$entrada ---"
    $inicio = Get-Date
    $pyArgs = @("-u", $scripto, "--modo", "video", "--prompt", $prompts[$i], "--imagen", $entrada, "--salida", $clip)
    if ($n -lt $total) { $pyArgs += "--no-rearrancar-strata" }
    & py @pyArgs 2>&1 | ForEach-Object { Escribir-Log ("[clip $n] " + $_) }
    $codigo = $LASTEXITCODE
    $duracion = (Get-Date) - $inicio

    if ($codigo -eq 0) {
        $ok++
        $resultados += "[OK]    $clip  (" + [math]::Round($duracion.TotalMinutes, 1) + " min)"
        Escribir-Log ("Clip $n/$total OK en " + [math]::Round($duracion.TotalMinutes, 1) + " min.")

        # Extraccion del ultimo frame para el clip siguiente (o portada del 6)
        $siguienteFrame = if ($n -lt $total) { "assets\frames\entrada_e" + ($n + 1) + ".png" } else { $portada }
        $extArgs = @("-u", $extractor, "--mp4", $clip, "--salida", $siguienteFrame)
        & py @extArgs 2>&1 | ForEach-Object { Escribir-Log ("[frame $n] " + $_) }
        if ($LASTEXITCODE -ne 0) {
            $fail++
            $resultados += "[ERROR] extraction $siguienteFrame  (cadena rota)"
            Escribir-Log "[ERROR] Fallo la extraccion del ultimo frame de $clip; la cadena se aborta."
            $cadenaRota = $true
        } else {
            $resultados += "[OK]    $siguienteFrame  (ultimo frame de $clip)"
        }
    } else {
        $fail++
        $resultados += "[ERROR] $clip  (exit $codigo)"
        Escribir-Log "[ERROR] Clip $n/$total FAIL (exit $codigo) tras " + [math]::Round($duracion.TotalMinutes, 1) + " min."
        Escribir-Log "[ERROR] CADENA ROTA: el clip siguiente necesita el ultimo frame de este clip. Se aborta el lote."
        $cadenaRota = $true
    }
}

# --------------------------------------------------------------
#  Resumen final + devolucion del sistema a estado normal
# --------------------------------------------------------------
Escribir-Log "=================================================="
Escribir-Log "RESUMEN: $ok OK / $fail ERROR (6 clips planificados)."
foreach ($r in $resultados) { Escribir-Log $r }
foreach ($c in $nombresClips) {
    $ruta = Join-Path $raiz ("assets\clips\" + $c)
    if (Test-Path $ruta) {
        $f = Get-Item $ruta
        Escribir-Log ("  Generado: " + $f.Name + " (" + [math]::Round($f.Length / 1MB, 2) + " MB)")
    }
}
if (Test-Path (Join-Path $raiz $portada)) {
    Escribir-Log "Portada candidata (ultimo frame del clip 6): $portada"
}
Escribir-Log "Verificacion final de Strata..."
Reparar-Strata | Out-Null
Escribir-Log "=== CADENA DE CLIPS 002 FINALIZADA $(Get-Date -Format 'HH:mm') === Puedes cerrar esta ventana."
Read-Host "Presiona Enter para salir"