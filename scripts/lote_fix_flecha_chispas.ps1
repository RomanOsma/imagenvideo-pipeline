# ==============================================================
#  lote_fix_flecha_chispas.ps1 - CORRECCION de dos fichas v2
#  rechazadas por el director (26-dic): ficha_03 (Flecha, galgo)
#  y ficha_06 (Chispas, jack russell). Se regeneran con semilla
#  nueva (aleatoria por diseno de generar_comfy.py) y con un
#  REFUERZO DE RASGOS FACIALES de cada raza, porque las firmas
#  canon de estas dos razas describen sobre todo el CUERPO y en
#  un retrato de cabeza grande diluyen la senal de la cara.
#  Las firmas canon se mantienen INTACTAS; el refuerzo se anade
#  despues. Las versiones rechazadas se respaldaron en
#  assets\fichas\rechazados_v2\ antes de sobrescribir.
#
#  Lanzar en ventana INDEPENDIENTE (Strata se detiene ~3 min):
#    (con el CWD en la raiz del proyecto:)
#    Start-Process cmd.exe -ArgumentList '/c', 'timeout /t 30 /nobreak & powershell -ExecutionPolicy Bypass -File scripts\lote_fix_flecha_chispas.ps1'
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
$log     = Join-Path $logDir ("lote_fix_fichas_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".log")

function Escribir-Log {
    param([string]$msg)
    $line = "[{0:HH:mm:ss}] {1}" -f (Get-Date), $msg
    Write-Host $line
    Add-Content -Path $log -Value $line -Encoding UTF8
}

# --------------------------------------------------------------
#  Linea de estilo v4 y formula del retrato de cabeza grande
#  (IDENTICAS a lote_fichas_v2.ps1: las 4 razas que si salieron
#  bien usan exactamente esta formula)
# --------------------------------------------------------------
$ESTILO_V4 = "3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, warm lighting"
$RETRATO  = "character identity portrait, large head portrait, head and face filling most of the frame, head and shoulders only on a human body, breed-accurate canine head sitting naturally on human shoulders, detailed fur texture on the face, expressive eyes, clear muzzle and ears, neutral upright posture"

function Prompt-Retrato-ConRefuerzo($firma, $refuerzo) {
    return ($ESTILO_V4 + ": " + $RETRATO + ", the head of " + $firma + ", " + $refuerzo + ", clean neutral light gray background, soft warm studio lighting")
}

# --------------------------------------------------------------
#  LISTA DE TAREAS (2 retratos; solo la ultima rearranca Strata)
#  Firma canon INTACTA (bibles/personajes.md) + refuerzo facial
# --------------------------------------------------------------
$tareas = @(
    @{ prompt = (Prompt-Retrato-ConRefuerzo "a slender fawn greyhound with elegant long legs and tense lean muscle, sleek athletic build" "with clearly breed-accurate greyhound facial features: a long narrow tapered muzzle, a slim elegant narrow skull, large dark almond-shaped expressive eyes, fine short smooth fawn colored fur on the face, refined thin face shape, the face must read unmistakably as a spanish greyhound"); salida = "assets\fichas\ficha_03_flecha.png" },
    @{ prompt = (Prompt-Retrato-ConRefuerzo "a small wiry white jack russell terrier with brown patches and an energetic lively posture" "with clearly breed-accurate jack russell terrier facial features: a broad skull, a short muzzle, small semi-erect ears folded forward at the top, white face fur with tan brown markings around the eyes and on the muzzle, bright alert dark eyes, wiry coarse fur texture on the face, the face must read unmistakably as a jack russell terrier"); salida = "assets\fichas\ficha_06_chispas.png" }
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
Escribir-Log "=== CORRECCION FICHAS V2 (Flecha + Chispas, refuerzo facial) iniciado $(Get-Date -Format 'dddd dd/MM/yyyy HH:mm') ==="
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
Escribir-Log "=== CORRECCION FICHAS V2 FINALIZADA $(Get-Date -Format 'HH:mm') === Puedes cerrar esta ventana."
Read-Host "Presiona Enter para salir"