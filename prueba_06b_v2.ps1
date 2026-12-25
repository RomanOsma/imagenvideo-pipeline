# ==============================================================
#  prueba_06b_v2.ps1 - Reintento de clip_06_b tras el reboot 14:44
#  El crash de las 14:14 fue una carrera de RAM (fix en
#  generar_comfy.py, commit d532504). El hipErrorLaunchFailure
#  de las 14:38 fue estado del driver HIP contaminado por el
#  crash; el reboot de las 14:44 lo limpio.
#
#  Flujo:
#    [0/5] Pre-check ComfyUI (puerto 8188)
#    [1/5] Canario FLUX (~25 s): valida la pipeline (puerta de
#          RAM + staging + copia) antes de gastar ~30 min
#    [2/5] Video clip_06_b (LTX-2.3 i2v desde el ultimo frame
#          de clip_05, ~26-30 min, timeout 3600 s)
#    [3/5] Informe del resultado (archivo + tamano + duracion)
#    [4/5] Verificacion de Strata (puerto 8080)
#
#  Lanzar desatendido (retardo 30 s para que la respuesta del
#  agente llegue antes de que el job detenga Strata):
#    Start-Process cmd.exe -ArgumentList '/c', 'timeout /t 30 /nobreak & powershell.exe -NoProfile -ExecutionPolicy Bypass -File prueba_06b_v2.ps1'
# ==============================================================

$ErrorActionPreference = "Continue"
$raiz = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $raiz   # generar_comfy.py resuelve flujos/ y assets/ relativas al CWD

$logFile = Join-Path $raiz "logs\prueba_06b_v2.log"
$scripto = Join-Path $raiz ".opencode\skills\comfy-artista\generar_comfy.py"

function Escribir-Log {
    param($msg)
    $line = "[{0}] {1}" -f (Get-Date -Format "HH:mm:ss"), $msg
    Write-Output $line
    Add-Content -Path $logFile -Value $line
}

Escribir-Log "=== PRUEBA clip_06_b v2 (post-reboot 14:44) ==="
Escribir-Log "Log: $logFile"

# [0/5] Pre-check de ComfyUI (margen 60 s)
$listo = $false
for ($i = 0; $i -lt 30; $i++) {
    try { Invoke-WebRequest -Uri "http://127.0.0.1:8188/system_stats" -UseBasicParsing -TimeoutSec 3 | Out-Null; $listo = $true; break } catch { }
    Start-Sleep -Seconds 2
}
if (-not $listo) {
    Escribir-Log "[ERROR] ComfyUI no responde en el puerto 8188. Abre Comfy Desktop y vuelve a lanzar. Aborto."
    exit 1
}
Escribir-Log "[OK] ComfyUI responde en el puerto 8188."

# [1/5] Canario FLUX: valida puerta de RAM + staging + copia de archivo
$canary = Join-Path $raiz "assets\canary_06b.png"
if (Test-Path $canary) { Remove-Item $canary -Force }
$pyArgsCanary = @("-u", $scripto, "--modo", "imagen", "--prompt", "night rain on wet cobblestone medieval plaza, cyan neon reflections, dark gritty graphic novel style, cinematic", "--salida", $canary, "--no-rearrancar-strata")
$t0 = Get-Date
Escribir-Log "[1/5] Canario FLUX (~25 s de render + liberacion de VRAM)..."
& py @pyArgsCanary 2>&1 | ForEach-Object { Escribir-Log ("[canary] " + $_) }
if (($LASTEXITCODE -ne 0) -or (-not (Test-Path $canary))) {
    Escribir-Log "[ERROR] Canario fallo (exit $LASTEXITCODE). Pipeline NO validada; abortando sin gastar ~30 min en el video."
    exit 1
}
$min = [math]::Round(((Get-Date) - $t0).TotalMinutes, 1)
Escribir-Log "[OK] Canario renderizado en $min min. Pipeline validada. Continuando al video."

# [2/5] Video clip_06_b (LTX-2.3 i2v, ~26-30 min; timeout 3600 s)
$HERO   = "Kaelen, a rugged Spanish cyber-swordsman in his 30s, scar across left eyebrow, tied-back dark hair, wearing a weathered charcoal trench coat over tactical slate armor, holding a glowing cyan plasma katana"
$RIVAL  = "Vespera, an agile assassin in sleek matte-black carbon-fiber exosuit with crimson neon circuit lines, silver bob haircut, glowing red cybernetic eyes, dual curved energy daggers"
$ESTILO = "dark gritty graphic novel art style, heavy ink linework, dramatic chiaroscuro lighting, rain-drenched ancient medieval stone square of Caceres Spain at midnight, wet cobblestone reflections, volumetric fog, cinematic 35mm lens, ultra-detailed"
$entrada = Join-Path $raiz "assets\clip_05_lastframe.png"
$destino = Join-Path $raiz "assets\clip_06_b.mp4"
if (-not (Test-Path $entrada)) {
    Escribir-Log "[ERROR] Falta la imagen de entrada $entrada. Aborto."
    exit 1
}
$prompt = "The assassin explodes into motion: she lunges forward through the rain, exosuit crimson circuits surging to overdrive, multiple crimson energy trails weaving and spiraling around her body, her dual daggers slashing in fast arcs, hair and coat whipping in the wind of her movement, while the swordsman braces and pivots to intercept, camera pulling back rapidly then settling to reveal the full assault spreading across the wet plaza, rain streaking past. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO
$pyArgs = @("-u", $scripto, "--modo", "video", "--prompt", $prompt, "--imagen", $entrada, "--salida", $destino, "--timeout", "3600")
$t0 = Get-Date
Escribir-Log "[2/5] Generando clip_06_b con LTX-2.3 i2v desde el ultimo frame de clip_05 (~26-30 min)..."
& py @pyArgs 2>&1 | ForEach-Object { Escribir-Log ("[clip06b] " + $_) }
$cod = $LASTEXITCODE
$min = [math]::Round(((Get-Date) - $t0).TotalMinutes, 1)

# [3/5] Informe del resultado
if (($cod -eq 0) -and (Test-Path $destino)) {
    $mb = [math]::Round((Get-Item $destino).Length / 1MB, 1)
    Escribir-Log "[OK] clip_06_b generado: $destino ($mb MB) en $min min."
} else {
    Escribir-Log "[ERROR] clip_06_b fallo (exit $cod) tras $min min. Firma de fallo en el log anterior (buscar hipErrorLaunchFailure / Staged / connection refused)."
}

# [4/5] Verificacion de Strata (el job de video ya lo rearranco; chequeo idempotente)
$ok = $false
for ($i = 0; $i -lt 15; $i++) {
    try { Invoke-WebRequest -Uri "http://127.0.0.1:8080" -UseBasicParsing -TimeoutSec 3 | Out-Null; $ok = $true; break } catch { }
    Start-Sleep -Seconds 4
}
if ($ok) { Escribir-Log "[OK] Strata responde en el puerto 8080." }
else { Escribir-Log "[AVISO] Strata no responde en 8080; reparar a mano: strata launch --model compact --family qwen4-35b-a3b --context 64k --access local --port 8080 --restart" }

Escribir-Log "=== FIN prueba_06b_v2 ==="
