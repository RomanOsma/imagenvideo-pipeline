# ==============================================================
#  noche_autonoma.ps1 - MODO NOCHE AUTONOMA (1 a 5+ maratones)
#
#  Ejecuta $Rondas rondas seguidas de 6 clips LTX-2 SIN
#  confirmacion, para aprovechar toda la ventana nocturna.
#  Default: 5 rondas (tomaB, tomaC, tomaD, tomaE, tomaF).
#
#  - Entrada de cada clip: los 6 frames FLUX aprobados
#  - Prompts: VERBATIM del guion 002 aprobado (estilo v4 Pixar
#    + LOC-C1 Caceres + firmas completas; enhancer APAGADO)
#  - Tomas independientes (semilla nueva por clip), comparables;
#    NO pisan la toma A (cadena ya terminada).
#
#  Resiliencia (pensado para funcionar sin nadie delante):
#    * Si un clip falla: recupera huerfano de output/video y
#      continua con el siguiente (no aborta la ronda).
#    * Si ComfyUI no responde: espera y reintenta hasta 45 min.
#    * Si la cola de ComfyUI esta ocupada: espera antes de enviar.
#    * Tras CADA ronda: hojas de contacto QC + montaje de los
#      6 clips en UN SOLO video (montages/episodio_002_<toma>.mp4).
#    * Al final: repara Strata y libera VRAM de ComfyUI.
#    * Log persistente en logs/noche_autonoma_*.log
#
#  SIN CONFIRMACIONES. Para pararlo: cerrar esta ventana o Ctrl+C.
#
#  Uso (CWD = raiz del proyecto):
#    powershell -ExecutionPolicy Bypass -File scripts\noche_autonoma.ps1
#    powershell -ExecutionPolicy Bypass -File scripts\noche_autonoma.ps1 -Rondas 1
#    powershell -ExecutionPolicy Bypass -File scripts\noche_autonoma.ps1 -Rondas 5
#    powershell -ExecutionPolicy Bypass -File scripts\noche_autonoma.ps1 -SoloValidar
#
#  Lanzador desatado recomendado:
#    Start-Process cmd.exe -ArgumentList '/c', 'timeout /t 30 /nobreak & scripts\noche_autonoma.bat'
# ==============================================================
param(
    [int]$Rondas = 5,
    [switch]$SoloValidar
)
$ErrorActionPreference = "Continue"

$raiz = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $raiz

$scripto   = Join-Path $raiz ".opencode\skills\comfy-artista\generar_comfy.py"
$montador  = Join-Path $raiz "scripts\montar_episodio.py"
$hojas     = Join-Path $raiz "scripts\hoja_contacto.py"
$logDir    = Join-Path $raiz "logs"
$clipsDir  = Join-Path $raiz "assets\clips"
$framesDir = Join-Path $raiz "assets\frames"
$qcDir     = Join-Path $raiz "assets\qc"
$montDir   = Join-Path $raiz "montages"
foreach ($d in @($logDir, $clipsDir, $framesDir, $qcDir, $montDir)) {
    New-Item -ItemType Directory -Force -Path $d | Out-Null
}
$log = Join-Path $logDir ("noche_autonoma_" + (Get-Date -Format "yyyyMMdd_HHmmss_fff") + ".log")

function Escribir-Log {
    param([string]$msg)
    $line = "[{0:HH:mm:ss}] {1}" -f (Get-Date), $msg
    Write-Host $line
    Add-Content -Path $log -Value $line -Encoding ASCII
}

# --------------------------------------------------------------
#  Validaciones y carga de fuentes de verdad
# --------------------------------------------------------------
if ($Rondas -lt 1 -or $Rondas -gt 20) {
    Write-Host "[ERROR] -Rondas debe estar entre 1 y 20."
    exit 1
}

$guion = Join-Path $raiz "guiones\guion_002_la_carrera_ciudad_monumental.md"
if (-not (Test-Path $guion)) { Escribir-Log "[ERROR] Falta el guion $guion."; exit 1 }
$prompts = @()
foreach ($linea in (Get-Content $guion -Encoding UTF8)) {
    if ($linea -match '^- Prompt \(EN\):\s*`(.+)`\s*$') { $prompts += $Matches[1] }
}
if ($prompts.Count -ne 6) { Escribir-Log "[ERROR] Se esperaban 6 prompts y se encontraron $($prompts.Count)."; exit 1 }

# Entradas canonicas (6 frames FLUX aprobados por el director)
$entradas = @(
    "assets\frames\escena_01_plaza_mayor.png",
    "assets\frames\escena_02_allejo_calculo.png",
    "assets\frames\escena_03_arranque_calle.png",
    "assets\frames\escena_04_atajo_allejo.png",
    "assets\frames\escena_05_arco_estrella.png",
    "assets\frames\escena_06_victoria_plaza.png"
)
$etiquetas = @("e1_salida","e2_calculo","e3_arranque","e4_atajo","e5_climax","e6_victoria")

foreach ($req in @($scripto, $montador, $hojas, (Join-Path $raiz "flujos\video_api.json"))) {
    if (-not (Test-Path $req)) { Escribir-Log "[ERROR] Falta archivo requerido: $req"; exit 1 }
}
if (-not (Get-Command py -ErrorAction SilentlyContinue)) { Escribir-Log "[ERROR] No hay 'py' en el PATH."; exit 1 }
foreach ($e in $entradas) {
    if (-not (Test-Path (Join-Path $raiz $e))) { Escribir-Log "[ERROR] Falta frame de entrada: $e"; exit 1 }
}

$listaRondas = @()
for ($r = 0; $r -lt $Rondas; $r++) {
    $listaRondas += ("toma" + [char]([int][char]'B' + $r))
}

# --------------------------------------------------------------
#  Funciones de resiliencia
# --------------------------------------------------------------
function Comfy-Vivo {
    try { Invoke-WebRequest -Uri "http://127.0.0.1:8188/system_stats" -UseBasicParsing -TimeoutSec 5 | Out-Null; return $true }
    catch { return $false }
}

function Comfy-Cola-Vacia {
    try {
        $q = Invoke-RestMethod -Uri "http://127.0.0.1:8188/queue" -TimeoutSec 5
        return (($q.queue_running.Count -eq 0) -and ($q.queue_pending.Count -eq 0))
    } catch { return $false }
}

function Esperar-Comfy {
    # Espera a que ComfyUI vuelva a responder y este sin cola. Max 45 min.
    $maxIntentos = 90  # 90 * 30s = 45 min
    for ($i = 1; $i -le $maxIntentos; $i++) {
        if ((Comfy-Vivo) -and (Comfy-Cola-Vacia)) { return $true }
        if (Comfy-Vivo) {
            Escribir-Log "ComfyUI ocupado o con cola (intento $i/$maxIntentos). Espero 30 s..."
        } else {
            Escribir-Log "ComfyUI no responde (intento $i/$maxIntentos). Espero 30 s..."
        }
        Start-Sleep -Seconds 30
    }
    return $false
}

function Reparar-Strata {
    param([int]$espera_seg = 150)
    try { Invoke-WebRequest -Uri "http://127.0.0.1:8080" -UseBasicParsing -TimeoutSec 3 | Out-Null; Escribir-Log "Strata OK en 8080."; return $true } catch { }
    Escribir-Log "Strata NO responde. Liberando VRAM y rearrancando (64K)..."
    & lms unload --all 2>&1 | Out-Null
    try { Invoke-WebRequest -Uri "http://127.0.0.1:8188/free" -Method Post -Body '{"unload_models": true, "free_memory": true}' -ContentType "application/json" -UseBasicParsing -TimeoutSec 5 | Out-Null } catch { }
    Start-Sleep -Seconds 5
    # Patron correcto (AGENTS.md): subprocess.Popen con CREATE_NO_WINDOW,
    # NUNCA cmd /c start /b.
    $pyRepara = "import subprocess; subprocess.Popen('strata launch --model compact --family qwen4-35b-a3b --context 64k --access local --port 8080 --restart', shell=True, creationflags=subprocess.CREATE_NO_WINDOW, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)"
    & py -c $pyRepara 2>&1 | Out-Null
    & py -c "import subprocess; subprocess.Popen('cmd /c timeout /t 10 /nobreak >nul && lms unload --all', shell=True, creationflags=subprocess.CREATE_NO_WINDOW, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)" 2>&1 | Out-Null
    $intentos = [math]::Ceiling($espera_seg / 2)
    for ($i = 0; $i -lt $intentos; $i++) {
        Start-Sleep -Seconds 2
        try { Invoke-WebRequest -Uri "http://127.0.0.1:8080" -UseBasicParsing -TimeoutSec 2 | Out-Null; Escribir-Log "[OK] Strata listo en 8080."; return $true } catch { }
    }
    Escribir-Log "[ERROR] Strata no respondio tras $espera_seg s."
    return $false
}

function Recuperar-Huerfano {
    # Si generar_comfy murio pero ComfyUI dejo el mp4 en output, lo copia al destino.
    param([string]$destino, [datetime]$desde)
    $outDir = Join-Path $env:LOCALAPPDATA "Comfy-Desktop\ComfyUI-Shared\output\video"
    if (-not (Test-Path $outDir)) { return $false }
    $candidato = Get-ChildItem $outDir -Filter *.mp4 -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -ge $desde } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($null -ne $candidato) {
        Copy-Item $candidato.FullName $destino -Force
        Escribir-Log "[RECUPERADO] Huerfano copiado: $($candidato.Name) -> $destino"
        return $true
    }
    return $false
}

function Hacer-Hoja {
    param([string]$clipRel)
    $stem = [System.IO.Path]::GetFileNameWithoutExtension($clipRel)
    $outRel = "assets\qc\$($stem)_hoja.png"
    try {
        & py $hojas --clip $clipRel --out $outRel --cada 2 2>&1 | Out-Null
        if (Test-Path (Join-Path $raiz $outRel)) {
            Escribir-Log "[QC] Hoja de contacto: $outRel"
        }
    } catch {
        Escribir-Log "[QC] No se pudo generar hoja de $clipRel (no bloqueante)."
    }
}

function Montar-Toma {
    param([string]$toma)
    $outRel = "montages\episodio_002_$toma.mp4"
    $outAbs = Join-Path $raiz $outRel
    if (Test-Path $outAbs) {
        Escribir-Log "[MONTAJE] Ya existe $outRel, se omite."
        return
    }
    Escribir-Log "[MONTAJE] Uniendo 6 clips de $toma en UN SOLO video -> $outRel ..."
    try {
        & py $montador --toma $toma --out $outRel 2>&1 | ForEach-Object { Escribir-Log ("[MONTAJE] " + $_) }
        if ((Test-Path $outAbs) -and ((Get-Item $outAbs).Length -gt 100000)) {
            $mb = [math]::Round((Get-Item $outAbs).Length/1MB, 2)
            Escribir-Log "[MONTAJE] [OK] $outRel listo ($mb MB)."
        } else {
            Escribir-Log "[MONTAJE] [WARN] No se genero $outRel; se puede reintentar manualmente."
        }
    } catch {
        Escribir-Log "[MONTAJE] [WARN] Error al montar $toma (no bloqueante): $_"
    }
}

# --------------------------------------------------------------
#  Plan y validacion en seco
# --------------------------------------------------------------
Escribir-Log "=== NOCHE AUTONOMA INICIADA $(Get-Date -Format 'dd/MM/yyyy HH:mm') ==="
Escribir-Log "Log: $log"
Escribir-Log "Rondas planificadas: $($listaRondas.Count) x 6 clips = $($listaRondas.Count * 6) clips max ($($listaRondas -join ', ')). Sin confirmaciones."
Escribir-Log "ComfyUI responde: $(Comfy-Vivo). Cola vacia: $(Comfy-Cola-Vacia)."
if ($SoloValidar) {
    Escribir-Log "[SOLO-VALIDAR] Validacion completa OK. No se ha lanzado ninguna generacion ni tocado la VRAM."
    exit 0
}
if (-not (Esperar-Comfy)) {
    Escribir-Log "[ERROR] ComfyUI no quedo disponible tras 45 min. Aborto."
    exit 1
}

# --------------------------------------------------------------
#  RONDAS AUTONOMAS
# --------------------------------------------------------------
$totalOk = 0; $totalFail = 0

foreach ($ronda in $listaRondas) {
    Escribir-Log "########## RONDA $ronda ##########"
    if (-not (Esperar-Comfy)) {
        Escribir-Log "[ERROR] ComfyUI no volvio tras 45 min. Se detiene la noche autonoma."
        break
    }
    $okR = 0; $failR = 0
    for ($i = 0; $i -lt 6; $i++) {
        $n = $i + 1
        $clip = "assets\clips\clip_{0:D2}_{1}_{2}.mp4" -f $n, $etiquetas[$i], $ronda
        $destinoAbs = Join-Path $raiz $clip
        $entrada = $entradas[$i]

        # Saltar si ya existe (reanudacion)
        if (Test-Path $destinoAbs) {
            $tam = (Get-Item $destinoAbs).Length
            if ($tam -gt 100000) {
                Escribir-Log "[SKIP] $clip ya existe ($([math]::Round($tam/1MB,2)) MB)."
                $okR++; $totalOk++
                continue
            }
        }

        if (-not (Esperar-Comfy)) {
            Escribir-Log "[ERROR] ComfyUI no responde antes del clip $n de $ronda. Se detiene."
            $failR++; $totalFail++; break
        }

        Escribir-Log "--- $ronda clip $n/6 [$clip] entrada=$entrada ---"
        $inicio = Get-Date
        # No rearrancar Strata entre clips; se repara al final de la noche
        $pyArgs = @("-u", $scripto, "--modo", "video", "--prompt", $prompts[$i], "--imagen", $entrada, "--salida", $clip, "--no-rearrancar-strata")
        & py @pyArgs 2>&1 | ForEach-Object { Escribir-Log ("[$ronda $n] " + $_) }
        $codigo = $LASTEXITCODE
        $dur = [math]::Round(((Get-Date) - $inicio).TotalMinutes, 1)

        $generado = (Test-Path $destinoAbs) -and ((Get-Item $destinoAbs).Length -gt 100000)
        if (-not $generado) {
            $generado = Recuperar-Huerfano -destino $destinoAbs -desde $inicio
        }

        if ($generado) {
            $okR++; $totalOk++
            $mb = [math]::Round((Get-Item $destinoAbs).Length/1MB,2)
            Escribir-Log "[OK] $ronda $n/6 listo en $dur min ($mb MB)."
            Hacer-Hoja -clipRel $clip
        } else {
            $failR++; $totalFail++
            Escribir-Log "[FAIL] $ronda $n/6 (exit $codigo, $dur min). Se continua con el siguiente."
        }
    }
    Escribir-Log "Resumen $ronda : $okR OK / $failR FAIL."
    if ($okR -eq 6) {
        Montar-Toma -toma $ronda
    } else {
        Escribir-Log "[MONTAJE] $ronda incompleta ($okR/6); no se monta video unificado de esta toma."
    }
}

# --------------------------------------------------------------
#  Cierre: reparar Strata y liberar VRAM
# --------------------------------------------------------------
Escribir-Log "=================================================="
Escribir-Log "RESUMEN NOCHE AUTONOMA: $totalOk OK / $totalFail FAIL de $($listaRondas.Count * 6) posibles."
Escribir-Log "Videos unificados en montages/:"
Get-ChildItem $montDir -Filter *.mp4 -ErrorAction SilentlyContinue | Sort-Object LastWriteTime | ForEach-Object {
    Escribir-Log ("  " + $_.Name + " (" + [math]::Round($_.Length/1MB,2) + " MB)")
}
Escribir-Log "Reparando Strata y liberando VRAM..."
Reparar-Strata | Out-Null
try { Invoke-WebRequest -Uri "http://127.0.0.1:8188/free" -Method Post -Body '{"unload_models": true, "free_memory": true}' -ContentType "application/json" -UseBasicParsing -TimeoutSec 5 | Out-Null; Escribir-Log "VRAM ComfyUI liberada." } catch { }
Escribir-Log "=== NOCHE AUTONOMA FINALIZADA $(Get-Date -Format 'HH:mm') ==="
