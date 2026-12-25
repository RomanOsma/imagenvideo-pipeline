# ==============================================================
#  clip12_y_union.ps1 - Regenera clip_12 (LTX-2.3 i2v desde
#  comic_38.png) y UNE los 12 clips en un unico video final.
#
#  Pensado para correr en una ventana INDEPENDIENTE, fuera de
#  cualquier timeout de OpenCode (~30 min el video). El job de
#  video detiene Strata al inicio y lo rearranca al final.
#
#  Lanzarlo (ventana desatada, desde la raiz del proyecto):
#    powershell.exe -NoProfile -ExecutionPolicy Bypass -File clip12_y_union.ps1
# ==============================================================

$ErrorActionPreference = "Continue"

$raiz = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $raiz   # generar_comfy.py resuelve flujos/ y assets/ relativas al CWD

$scripto = Join-Path $raiz ".opencode\skills\comfy-artista\generar_comfy.py"
$ffmpeg  = "C:\Program Files\Virtual Desktop Streamer\ffmpeg.exe"
$logDir  = Join-Path $raiz "logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$log     = Join-Path $logDir ("clip12_union_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".log")

function Escribir-Log {
    param([string]$msg)
    $line = "[{0:HH:mm:ss}] {1}" -f (Get-Date), $msg
    Write-Host $line
    Add-Content -Path $log -Value $line -Encoding UTF8
}

# Continuidad IDENTICA a maraton_nocturno.ps1 (mismos valores)
$HERO   = "Kaelen, a rugged Spanish cyber-swordsman in his 30s, scar across left eyebrow, tied-back dark hair, wearing a weathered charcoal trench coat over tactical slate armor, holding a glowing cyan plasma katana"
$RIVAL  = "Vespera, an agile assassin in sleek matte-black carbon-fiber exosuit with crimson neon circuit lines, silver bob haircut, glowing red cybernetic eyes, dual curved energy daggers"
$ESTILO = "dark gritty graphic novel art style, heavy ink linework, dramatic chiaroscuro lighting, rain-drenched ancient medieval stone square of Caceres Spain at midnight, wet cobblestone reflections, volumetric fog, cinematic 35mm lens, ultra-detailed"

# Prompt EXACTO de la tarea clip_12 del maraton (linea 106)
$prompt  = "Two silhouettes walking away in opposite directions across the empty plaza, reflections stretching in the wet cobblestones, camera slowly rising. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO
$entrada = Join-Path $raiz "assets\comic_38.png"
$destino = "assets\clip_12.mp4"
$final   = "assets\duelo_completo.mp4"

if (-not (Get-Command py -ErrorAction SilentlyContinue)) {
    Escribir-Log "[ERROR] El launcher 'py' no esta en el PATH. Aborto."
    Read-Host "Presiona Enter para salir"
    exit 1
}
if (-not (Test-Path $scripto)) {
    Escribir-Log "[ERROR] No existe $scripto. Aborto."
    Read-Host "Presiona Enter para salir"
    exit 1
}
if (-not (Test-Path $ffmpeg)) {
    Escribir-Log "[ERROR] No existe ffmpeg en $ffmpeg. Se generara clip_12 pero se omite la union."
}

Escribir-Log "=== REGENERACION clip_12 + UNION de los 12 clips iniciada $(Get-Date -Format 'dddd dd/MM/yyyy HH:mm') ==="
Escribir-Log "Log: $log"

# Retardo de 30 s: la respuesta del agente debe salir ANTES de que el
# job detenga Strata (Strata es el backend de inferencia del agente).
Escribir-Log "Esperando 30 s antes de detener Strata..."
Start-Sleep -Seconds 30

# Pre-check de ComfyUI antes de tocar la VRAM
try {
    Invoke-WebRequest -Uri "http://127.0.0.1:8188/system_stats" -UseBasicParsing -TimeoutSec 5 | Out-Null
    Escribir-Log "[OK] ComfyUI responde en el puerto 8188."
} catch {
    Escribir-Log "[ERROR] ComfyUI no responde en el puerto 8188. Abre ComfyUI Desktop y vuelve a lanzar."
    Read-Host "Presiona Enter para salir"
    exit 1
}

if (-not (Test-Path $entrada)) {
    Escribir-Log "[ERROR] Falta la imagen de entrada $entrada. Aborto."
    Read-Host "Presiona Enter para salir"
    exit 1
}

# --------------------------------------------------------------
#  [1/3] Regenerar clip_12 (job unico: generar_comfy.py detiene
#  Strata al inicio y lo rearranca al final; NO lleva
#  --no-rearrancar-strata porque es la unica tarea)
# --------------------------------------------------------------
Escribir-Log "[1/3] Generando clip_12 con LTX-2.3 i2v desde comic_38.png (~26-30 min)..."
$t0 = Get-Date
$pyArgs = @("-u", $scripto, "--modo", "video", "--prompt", $prompt, "--imagen", $entrada, "--salida", $destino)
& py @pyArgs 2>&1 | ForEach-Object { Escribir-Log ("[clip12] " + $_) }
$codigo = $LASTEXITCODE
$min = [math]::Round(((Get-Date) - $t0).TotalMinutes, 1)
if ($codigo -eq 0 -and (Test-Path $destino)) {
    Escribir-Log ("[OK] clip_12.mp4 generado en " + $min + " min (" + [math]::Round((Get-Item $destino).Length/1MB, 2) + " MB).")
} else {
    Escribir-Log ("[ERROR] clip_12 FALLA (exit $codigo) tras " + $min + " min. Se omite la union.")
    Read-Host "Presiona Enter para salir"
    exit 1
}

# --------------------------------------------------------------
#  [2/3] Lista de los 12 clips para el demuxer concat de ffmpeg
# --------------------------------------------------------------
Escribir-Log "[2/3] Creando lista de los 12 clips..."
$listFile = Join-Path $logDir "concat_clip12.txt"
$lineas = @()
foreach ($i in 1..12) {
    $c = Join-Path $raiz ("assets\clip_{0:d2}.mp4" -f $i)
    if (-not (Test-Path $c)) {
        Escribir-Log ("[ERROR] Falta " + $c + ". Aborto la union.")
        Read-Host "Presiona Enter para salir"
        exit 1
    }
    $lineas += "file '" + $c + "'"
}
$lineas | Set-Content -Path $listFile -Encoding ASCII
Escribir-Log "Lista creada: $listFile (12 entradas)"

# --------------------------------------------------------------
#  [3/3] Union con COPIA DE FLUJO (los 12 clips comparten codec
#  AV1 + AAC 48kHz, sin recodificar = sin perdida y en segundos)
# --------------------------------------------------------------
if (-not (Test-Path $ffmpeg)) {
    Escribir-Log "[ERROR] Sin ffmpeg no puedo unir. clip_12 existe; une manualmente con:"
    Escribir-Log ("  ffmpeg -f concat -safe 0 -i " + $listFile + " -c copy " + $final)
    Read-Host "Presiona Enter para salir"
    exit 1
}
Escribir-Log "[3/3] Uniendo clip_01..clip_12 con ffmpeg -c copy..."
$t1 = Get-Date
& $ffmpeg -y -f concat -safe 0 -i $listFile -c copy -movflags +faststart $final 2>&1 |
    ForEach-Object { Escribir-Log ("[union] " + $_) }
$seg = [math]::Round(((Get-Date) - $t1).TotalSeconds, 1)
if ((Test-Path $final) -and ((Get-Item $final).Length -gt 1MB)) {
    $info = & $ffmpeg -i $final 2>&1 | Out-String
    $dur = if ($info -match 'Duration:\s*([0-9:.]+)') { $Matches[1] } else { "?" }
    Escribir-Log ("[OK] VIDEO FINAL: " + $final + " | duracion " + $dur + " | " + [math]::Round((Get-Item $final).Length/1MB, 1) + " MB | union en " + $seg + " s.")
} else {
    Escribir-Log "[ERROR] La union fallo o el resultado es demasiado pequeno. Revisa el log."
    Read-Host "Presiona Enter para salir"
    exit 1
}

# --------------------------------------------------------------
#  Verificacion final de Strata (idempotente; generar_comfy.py ya
#  lo rearranca, esto es una doble comprobacion por seguridad)
# --------------------------------------------------------------
try {
    Invoke-WebRequest -Uri "http://127.0.0.1:8080" -UseBasicParsing -TimeoutSec 5 | Out-Null
    Escribir-Log "[OK] Strata responde en el puerto 8080."
} catch {
    Escribir-Log "[AVISO] Strata no responde; liberando VRAM y rearrancando (64K)..."
    & lms unload --all 2>&1 | Out-Null
    Start-Sleep -Seconds 5
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c strata launch --model compact --family qwen4-35b-a3b --context 64k --access local --port 8080 --restart" -WindowStyle Hidden
    $intentos = 75
    for ($i = 0; $i -lt $intentos; $i++) {
        Start-Sleep -Seconds 2
        try {
            Invoke-WebRequest -Uri "http://127.0.0.1:8080" -UseBasicParsing -TimeoutSec 2 | Out-Null
            Escribir-Log "[OK] Strata listo y respondiendo en el puerto 8080."
            break
        } catch { }
    }
}

Escribir-Log "=== FINALIZADO $(Get-Date -Format 'HH:mm') === Puedes cerrar esta ventana."
Read-Host "Presiona Enter para salir"