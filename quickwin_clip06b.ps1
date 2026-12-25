# ==============================================================
#  quickwin_clip06b.ps1 - Prueba rapida de mejora de movimiento:
#  regenera clip_06 encadenando el ULTIMO FRAME de clip_05 como
#  imagen de entrada (continuidad real) con un prompt ya cinemato-
#  graphico centrado en MOVIMIENTO. Potenciador gemma-3 APAGADO
#  (320:328=false): su pase extra de modelo tumba la GPU con --lowvram
#  (hipErrorLaunchFailure, cuelgues del 24 y 25 dic).
#
#  Resultado esperado: assets\clip_06_b.mp4 (para comparar con el
#  estatico assets\clip_06.mp4).
#
#  Pensado para correr en una ventana INDEPENDIENTE (~26-30 min).
#  El job detiene Strata al inicio y lo rearranca al final.
#
#  Lanzar (ventana desatada, desde la raiz del proyecto):
#    powershell.exe -NoProfile -ExecutionPolicy Bypass -File quickwin_clip06b.ps1
# ==============================================================

$ErrorActionPreference = "Continue"

$raiz = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $raiz   # generar_comfy.py resuelve flujos/ y assets/ relativas al CWD

$scripto = Join-Path $raiz ".opencode\skills\comfy-artista\generar_comfy.py"
$logDir  = Join-Path $raiz "logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$log     = Join-Path $logDir ("quickwin_clip06b_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".log")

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

# Prompt ya escrito en lenguaje cinematografico LTX-2 (movimiento de
# camara y accion continua explicitos). El potenciador gemma-3 esta
# APAGADO (320:328=false). Continua la accion del ultimo frame de clip_05.
$prompt  = "The assassin explodes into motion: she lunges forward through the rain, exosuit crimson circuits surging to overdrive, multiple crimson energy trails weaving and spiraling around her body, her dual daggers slashing in fast arcs, hair and coat whipping in the wind of her movement, while the swordsman braces and pivots to intercept, camera pulling back rapidly then settling to reveal the full assault spreading across the wet plaza, rain streaking past. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO
$entrada = Join-Path $raiz "assets\clip_05_lastframe.png"
$destino = "assets\clip_06_b.mp4"

# Sleep guard: mantiene el PC despierto durante el job (ES_CONTINUOUS |
# ES_SYSTEM_REQUIRED = 0x80000001). Se libera al final del script y el
# sistema lo suelta automaticamente si el proceso muere.
$okGuard = $false
try {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class SleepGuard {
    [DllImport("kernel32.dll")]
    public static extern uint SetThreadExecutionState(uint esFlags);
}
"@
    $okGuard = ([SleepGuard]::SetThreadExecutionState(0x80000001) -ne 0)
    if ($okGuard) { Write-Host "[OK] Sleep guard activo: el PC no dormira durante el job." }
    else { Write-Host "[AVISO] Sleep guard no aplicado (best-effort)." }
} catch {
    Write-Host "[AVISO] Sleep guard no disponible ($($_.Exception.Message))."
}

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

# Comprobacion del potenciador de prompts en el flujo de video
$flujo = Join-Path $raiz "flujos\video_api.json"
try {
    $json = Get-Content -Raw -Path $flujo | ConvertFrom-Json
    $enhancerOn = $json.'320:328'.inputs.value
    if ($enhancerOn -eq $true) {
        Escribir-Log "[OK] Potenciador de prompts (gemma-3) ACTIVADO en video_api.json."
    } else {
        Escribir-Log "[AVISO] El potenciador 320:328 esta en '$enhancerOn'. El clip se generara sin reescritura cinematografica."
    }
} catch {
    Escribir-Log "[AVISO] No puedo verificar el potenciador ($($_.Exception.Message)). Continuo."
}

Escribir-Log "=== QUICK-WIN clip_06_b iniciada $(Get-Date -Format 'dddd dd/MM/yyyy HH:mm') ==="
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
    Escribir-Log "[ERROR] Falta la imagen de entrada $entrada (ultimo frame de clip_05). Aborto."
    Read-Host "Presiona Enter para salir"
    exit 1
}

# --------------------------------------------------------------
#  Regenerar clip_06_b (job unico: generar_comfy.py detiene Strata
#  al inicio y lo rearranca al final; NO lleva --no-rearrancar-strata
#  porque es la unica tarea)
# --------------------------------------------------------------
Escribir-Log "[1/2] Generando clip_06_b con LTX-2.3 i2v desde el ultimo frame de clip_05 (~26-30 min)..."
$t0 = Get-Date
# --timeout 3600: margen de seguridad; 2400 s (40 min) se corto con el
# hang de la noche (ComfyUI zombi por hipErrorLaunchFailure).
$pyArgs = @("-u", $scripto, "--modo", "video", "--prompt", $prompt, "--imagen", $entrada, "--salida", $destino, "--timeout", "3600")
& py @pyArgs 2>&1 | ForEach-Object { Escribir-Log ("[clip06b] " + $_) }
$codigo = $LASTEXITCODE
$min = [math]::Round(((Get-Date) - $t0).TotalMinutes, 1)
if ($codigo -eq 0 -and (Test-Path $destino)) {
    Escribir-Log ("[OK] clip_06_b.mp4 generado en " + $min + " min (" + [math]::Round((Get-Item $destino).Length/1MB, 2) + " MB).")
} else {
    Escribir-Log ("[ERROR] clip_06_b FALLA (exit $codigo) tras " + $min + " min.")
    Read-Host "Presiona Enter para salir"
    exit 1
}

# --------------------------------------------------------------
#  Comparacion A/B: tamano y duracion del nuevo clip vs el viejo
# --------------------------------------------------------------
Escribir-Log "[2/2] Comparacion A/B con el clip_06 estatico actual..."
foreach ($f in @("assets\clip_06.mp4", $destino)) {
    if (Test-Path $f) {
        $info = & "C:\Program Files\Virtual Desktop Streamer\ffmpeg.exe" -i $f 2>&1 | Out-String
        $dur = if ($info -match 'Duration:\s*([0-9:.]+)') { $Matches[1] } else { "?" }
        Escribir-Log ("  " + $f + " | duracion " + $dur + " | " + [math]::Round((Get-Item $f).Length/1MB, 2) + " MB")
    } else {
        Escribir-Log ("  " + $f + " | NO EXISTE")
    }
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

if ($okGuard) { [SleepGuard]::SetThreadExecutionState(0x80000000) | Out-Null; Escribir-Log "[OK] Sleep guard liberado (el PC vuelve a poder dormir)." }

Escribir-Log "=== FINALIZADO $(Get-Date -Format 'HH:mm') === Abre assets\clip_06_b.mp4 y comparalo con assets\clip_06.mp4."
Read-Host "Presiona Enter para salir"
