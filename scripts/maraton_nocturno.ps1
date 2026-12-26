# ==============================================================
#  maraton_nocturno.ps1 - Marathon de generacion local
#  (Strata <-> LM Studio <-> ComfyUI sobre la RX 7800 XT)
#
#  Disenado para correr en una ventana INDEPENDIENTE, fuera de
#  cualquier timeout de OpenCode (los videos de LTX-2 tardan 25-40 min):
#
#    Opcion A (un clic): doble clic en maraton.bat
#    Opcion B (ventana desatada desde cualquier terminal):
#      Start-Process powershell -NoExit -File maraton_nocturno.ps1
#
#  IMPORTANTE: edita la lista de tareas abajo antes de lanzarlo.
#  El script DEBE ejecutarse desde la raiz del proyecto (se auto-localiza).
# ==============================================================

$ErrorActionPreference = "Continue"

$raiz = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $raiz   # generar_comfy.py resuelve flujos/ y assets/ relativas al CWD

$scripto = Join-Path $raiz ".opencode\skills\comfy-artista\generar_comfy.py"
$logDir  = Join-Path $raiz "logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$log     = Join-Path $logDir ("maraton_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".log")

function Escribir-Log {
    param([string]$msg)
    $line = "[{0:HH:mm:ss}] {1}" -f (Get-Date), $msg
    Write-Host $line
    Add-Content -Path $log -Value $line -Encoding UTF8
}

# --------------------------------------------------------------
#  LISTA DE TAREAS - historia epica "Duelo en la Plaza de Santa Maria
#  (Caceres, 2099)": 40 vinetas FLUX.1 (comic_01..40) + 12 videos de
#  accion LTX-2.3 (clip_01..12) que animan las vinetas clave.
#    modo:   "imagen" o "video"
#    flujo:  omitido/$null = default (flux_api.json en imagen,
#            video_api.json en video)
#    imagen: imagen de entrada para modo video (se omite si falta)
#    salida: ruta destino, relativa a la raiz del proyecto
#  Cada prompt lleva la descripcion COMPLETA de los personajes que
#  aparecen mas el estilo y lugar fijos (continuidad total).
# --------------------------------------------------------------
$HERO   = "Kaelen, a rugged Spanish cyber-swordsman in his 30s, scar across left eyebrow, tied-back dark hair, wearing a weathered charcoal trench coat over tactical slate armor, holding a glowing cyan plasma katana"
$RIVAL  = "Vespera, an agile assassin in sleek matte-black carbon-fiber exosuit with crimson neon circuit lines, silver bob haircut, glowing red cybernetic eyes, dual curved energy daggers"
$ESTILO = "dark gritty graphic novel art style, heavy ink linework, dramatic chiaroscuro lighting, rain-drenched ancient medieval stone square of Caceres Spain at midnight, wet cobblestone reflections, volumetric fog, cinematic 35mm lens, ultra-detailed"

$tareas = @(
    # ================= Vinetas 01-10 =================
    @{ modo = "imagen"; prompt = ("Establishing wide shot: the empty medieval stone square at midnight, rain streaking the wet cobblestones, neon holographic signs flickering between ancient facades, thick volumetric fog. " + $ESTILO); salida = "assets\comic_01.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("A lone figure walking in from the left edge of the square, trench coat dripping wet, plasma katana dim in hand, camera low and gritty. Featuring " + $HERO + ". " + $ESTILO); salida = "assets\comic_02.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Close-up of a scarred face with cyan light reflecting in the eyes, rain dripping from tied-back dark hair, jaw set hard. Featuring " + $HERO + ". " + $ESTILO); salida = "assets\comic_03.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("A sleek figure descending from a rooftop shadow, crimson neon circuits igniting along the exosuit seams, silver bob hair glowing. Featuring " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_04.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Wide confrontation shot: the two facing each other across the wet square, fog swirling between them, cyan and crimson reflections stretching over the cobblestones. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_05.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("First clash: plasma katana striking energy daggers, sparks exploding, both bodies mid-motion, heavy ink impact lines. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_06.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("The assassin dodging away leaving a crimson afterimage trail while the cyan slash cuts only fog. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_07.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Fighting stance planted with both feet, cyan blade raised high, rain running down the glowing edge. Featuring " + $HERO + ". " + $ESTILO); salida = "assets\comic_08.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Extreme close-up of raindrops hitting the glowing cyan blade edge, each drop vaporizing in a tiny flash. Featuring " + $HERO + ". " + $ESTILO); salida = "assets\comic_09.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Close-up of a smirking face with glowing red cybernetic eyes, crimson dagger tips gleaming in the rain. Featuring " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_10.png"; imagen = $null },
    # ================= Vinetas 11-24 =================
    @{ modo = "imagen"; prompt = ("Second clash: plasma trails arcing across the cobblestones, shockwave cracking the wet stone, both fighters locked in a blade lock. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_11.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Close-up of a cracked cobblestone: fissure glowing with reflected neon, puddle water swirling around it. " + $ESTILO); salida = "assets\comic_12.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("A spinning energy dagger hurled across the square, crimson trail spiraling through the rain. Featuring " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_13.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("The dagger deflected by a precise cyan slash, fragments scattering through the fog. Featuring " + $HERO + ". " + $ESTILO); salida = "assets\comic_14.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Close-up of burning resolve, cyan light illuminating the scar across the eyebrow. Featuring " + $HERO + ". " + $ESTILO); salida = "assets\comic_15.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Aerial duel: both leaping between medieval rooftops, rain and fog below, crimson and cyan trails crossing in mid-air. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_16.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Landing on top of the ancient stone statue in the middle of the square, exosuit circuits flaring. Featuring " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_17.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Sprinting along the wet cobblestones with speed lines, coat flaring, blade trailing cyan light. Featuring " + $HERO + ". " + $ESTILO); salida = "assets\comic_18.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Wide shot: both circling each other around the statue, fog swirling, reflections stretching across the wet stone. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_19.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Blade lock: katana and energy daggers crossed in an X shape, sparks raining down, eyes meeting. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_20.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("A thrown crimson dagger grazing the charcoal coat, fabric tearing, a burn glowing on the slate armor beneath. Featuring " + $HERO + ". " + $ESTILO); salida = "assets\comic_21.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("The counter: a cyan arc so sharp it cuts through the curtain of rain itself, steam rising from the wet stone. Featuring " + $HERO + ". " + $ESTILO); salida = "assets\comic_22.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("The exosuit sparking and smoking, one crimson circuit line flickering out, the assassin staggering. Featuring " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_23.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("A breathing pause: both fighters still, rain falling steadily, their reflections trembling in the puddles. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_24.png"; imagen = $null },
    # ================= Vinetas 25-40 =================
    @{ modo = "imagen"; prompt = ("The swordsman lowering his plasma katana for a heartbeat, speaking into the fog, while the assassin listens with daggers still raised. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_25.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("The full assault: exosuit in overdrive, multiple crimson trails weaving through the rain toward the waiting swordsman. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_26.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("The plasma katana ignited to full power, blazing cyan aura, heat shimmer distorting the rain. Featuring " + $HERO + ". " + $ESTILO); salida = "assets\comic_27.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Clash at the ancient statue: massive shockwave, puddles exploding outward, both silhouettes locked in the blast. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_28.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Slow-motion blade lock: cyan and crimson edges pressed together, eyes meeting, rain frozen mid-air. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_29.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("A wrist twist breaking free of the blade lock, cyan arc sweeping upward in a brilliant curve. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_30.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("The exosuit overheating: crimson lines pulsing erratically, heat haze glowing around the assassin. Featuring " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_31.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("The final lunge: charging through the volumetric fog, coat streaming behind, katana extended straight ahead. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_32.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("The last defense: both daggers crossed into a crimson shield-like lattice of light. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_33.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("The decisive strike: a single cyan slash shattering the crimson lattice, daggers breaking apart in mid-air. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_34.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Aftermath: the assassin kneeling wounded on the wet stone, exosuit dimming, crimson eyes fading, while the swordsman stands over her. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_35.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Sheathing the plasma katana, the cyan glow extinguishing slowly, the rain beginning to ease. Featuring " + $HERO + ". " + $ESTILO); salida = "assets\comic_36.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("The square returning to silence: neon signs flickering off, mist thinning, cobblestones still wet and reflective. " + $ESTILO); salida = "assets\comic_37.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Two silhouettes walking away in opposite directions, reflections stretching long across the wet plaza. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\comic_38.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Overhead shot from the rooftop: rain thinning to a drizzle, the statue wet stone gleaming, faint cyan and crimson embers fading. " + $ESTILO); salida = "assets\comic_39.png"; imagen = $null },
    @{ modo = "imagen"; prompt = ("Final panel: the empty square with one crimson dagger lying on the wet cobblestone, ink splatter around it, faint cyan glow fading away. " + $ESTILO); salida = "assets\comic_40.png"; imagen = $null },
    # ================= Videos de accion LTX-2.3 (12) =================
    # clip_XX anima la vineta comic_XX senalada en "imagen" (i2v):
    @{ modo = "video"; prompt = ("Both fighters dash toward each other and collide mid-air, plasma katana striking energy daggers, sparks exploding, rain scattering, camera pushing in fast with dramatic impact. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\clip_01.mp4"; imagen = "assets\comic_06.png" },
    @{ modo = "video"; prompt = ("Slow-motion blade lock, cyan and crimson edges grinding against each other, shockwave rippling across wet cobblestones, puddles exploding outward, camera orbiting slowly. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\clip_02.mp4"; imagen = "assets\comic_11.png" },
    @{ modo = "video"; prompt = ("The two leaping between medieval rooftops in a smooth aerial duel, crimson and cyan trails crossing through the fog, camera tracking the jump with natural motion. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\clip_03.mp4"; imagen = "assets\comic_16.png" },
    @{ modo = "video"; prompt = ("Blades crossed in an X-shape lock, sparks raining down, both fighters straining with micro-movements, camera slowly orbiting around them. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\clip_04.mp4"; imagen = "assets\comic_20.png" },
    @{ modo = "video"; prompt = ("A sweeping cyan arc cuts through the curtain of rain, steam rising from the wet stone, the rival recoiling, camera tracking the slash smoothly. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\clip_05.mp4"; imagen = "assets\comic_22.png" },
    @{ modo = "video"; prompt = ("The assassin exosuit surging into overdrive, multiple crimson trails weaving through the rain, camera pulling back to reveal the full assault. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\clip_06.mp4"; imagen = "assets\comic_26.png" },
    @{ modo = "video"; prompt = ("Massive shockwave detonating at the ancient statue, puddles exploding outward, both silhouettes locked in the blast, camera shaking slightly then stabilizing. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\clip_07.mp4"; imagen = "assets\comic_28.png" },
    @{ modo = "video"; prompt = ("A wrist twist breaking the blade lock free, cyan arc sweeping upward in slow motion, rain frozen then falling again, camera holding the moment. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\clip_08.mp4"; imagen = "assets\comic_30.png" },
    @{ modo = "video"; prompt = ("The swordsman charging through volumetric fog, coat streaming behind him, katana extended, camera tracking the lunge with smooth cinematic motion. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\clip_09.mp4"; imagen = "assets\comic_32.png" },
    @{ modo = "video"; prompt = ("A single decisive cyan slash shattering the crimson dagger lattice, fragments scattering through the rain, camera holding the moment of impact then pulling back. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\clip_10.mp4"; imagen = "assets\comic_34.png" },
    @{ modo = "video"; prompt = ("The wounded assassin settling to her knees on wet stone, crimson circuits fading, rain dripping steadily, camera slowly pushing in on her face. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\clip_11.mp4"; imagen = "assets\comic_35.png" },
    @{ modo = "video"; prompt = ("Two silhouettes walking away in opposite directions across the empty plaza, reflections stretching in the wet cobblestones, camera slowly rising. Featuring " + $HERO + " and " + $RIVAL + ". " + $ESTILO); salida = "assets\clip_12.mp4"; imagen = "assets\comic_38.png" }
)

if (-not (Get-Command py -ErrorAction SilentlyContinue)) {
    Escribir-Log "[ERROR] El launcher 'py' no esta en el PATH. Instala Python o usa 'python'."
    Read-Host "Presiona Enter para salir"
    exit 1
}

if (-not (Test-Path $scripto)) {
    Escribir-Log "[ERROR] No existe $scripto. Ejecuta este script desde la raiz del proyecto."
    Read-Host "Presiona Enter para salir"
    exit 1
}

if ($tareas.Count -eq 0) {
    Escribir-Log 'La lista de tareas esta vacia. Edita el bloque $tareas al inicio del script y vuelve a lanzarlo.'
    Read-Host "Presiona Enter para salir"
    exit 1
}

# --------------------------------------------------------------
#  Reparacion de Strata (idempotente): si no responde en el puerto
#  8080, libera VRAM y lo vuelve a levantar con 64K contexto.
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
    Escribir-Log "[ERROR] Strata no respondio tras $espera_seg s. Revisa el servicio 'strata' manualmente."
    return $false
}

# --------------------------------------------------------------
#  Arranque
# --------------------------------------------------------------
Escribir-Log "=== MARATON NOCTURNO iniciado $(Get-Date -Format 'dddd dd/MM/yyyy HH:mm') ==="
Escribir-Log "Log: $log"
Escribir-Log "Tareas planificadas ($($tareas.Count)):"
foreach ($t in $tareas) {
    $preview = $t.prompt
    if ($preview.Length -gt 90) { $preview = $preview.Substring(0, 90) + "..." }
    Escribir-Log ("  [" + $t.modo + "] " + $preview + "  ->  " + $t.salida)
}

# Pre-check: ComfyUI encendido ANTES de tocar la VRAM (mismo criterio que el .py)
try {
    Invoke-WebRequest -Uri "http://127.0.0.1:8188/system_stats" -UseBasicParsing -TimeoutSec 5 | Out-Null
} catch {
    Escribir-Log "[ERROR] ComfyUI no responde en el puerto 8188. Abre ComfyUI Desktop y vuelve a lanzar el maraton."
    Read-Host "Presiona Enter para salir"
    exit 1
}

$ok = 0; $fail = 0; $resultados = @()
$total = $tareas.Count

for ($i = 0; $i -lt $total; $i++) {
    $t = $tareas[$i]
    $n = $i + 1

    # Cada tarea exige ComfyUI vivo; si cae a mitad del maraton, abortamos el
    # resto (las siguientes fallarian en segundos) y pasamos al resumen final.
    try {
        Invoke-WebRequest -Uri "http://127.0.0.1:8188/system_stats" -UseBasicParsing -TimeoutSec 5 | Out-Null
    } catch {
        Escribir-Log "[ERROR] ComfyUI dejo de responder; se abortan las $($total - $n + 1) tareas restantes."
        break
    }

    Escribir-Log "--- Tarea $n/$total [$($t.modo)] -> $($t.salida) ---"
    $inicio = Get-Date

    $pyArgs = @("-u", $scripto, "--modo", $t.modo, "--prompt", $t.prompt, "--salida", $t.salida)
    if ($t.flujo)        { $pyArgs += @("--flujo",  $t.flujo) }
    if ($t.imagen)       { $pyArgs += @("--imagen", $t.imagen) }
    # Regla AGENTS.md: entre tareas no se rearranca Strata; solo al final.
    if ($n -lt $total)   { $pyArgs += "--no-rearrancar-strata" }

    # Si un video exige una imagen de entrada que no existe, se omite (no aborta el maraton)
    if ($t.imagen -and -not (Test-Path $t.imagen)) {
        Escribir-Log ("[SKIP] Tarea $n/$total omitida: falta la imagen de entrada " + $t.imagen + ".")
        $resultados += "[SKIP]  $($t.salida)  (falta imagen de entrada)"
        continue
    }

    & py @pyArgs 2>&1 | ForEach-Object { Escribir-Log ("[tarea $n] " + $_) }
    $codigo = $LASTEXITCODE
    $duracion = (Get-Date) - $inicio

    if ($codigo -eq 0) {
        $ok++
        $resultados += "[OK]    $($t.salida)  (" + [math]::Round($duracion.TotalMinutes, 1) + " min)"
        Escribir-Log ("Tarea $n/$total OK en " + [math]::Round($duracion.TotalMinutes, 1) + " min.")
    } else {
        $fail++
        $resultados += "[ERROR] $($t.salida)  (exit $codigo)"
        Escribir-Log ("Tarea $n/$total FAIL (exit $codigo) tras " + [math]::Round($duracion.TotalMinutes, 1) + " min.")
    }
}

# --------------------------------------------------------------
#  Resumen final + devolucion del sistema a estado normal (Strata arriba)
# --------------------------------------------------------------
Escribir-Log "=================================================="
Escribir-Log "RESUMEN: $ok OK / $fail ERROR de $total tareas."
foreach ($r in $resultados) { Escribir-Log $r }
foreach ($t in $tareas) {
    if (Test-Path $t.salida) {
        $f = Get-Item $t.salida
        Escribir-Log ("  Generado: " + $f.Name + " (" + [math]::Round($f.Length / 1MB, 2) + " MB)")
    }
}
Escribir-Log "Verificacion final de Strata..."
Reparar-Strata | Out-Null
Escribir-Log "=== MARATON FINALIZADO $(Get-Date -Format 'HH:mm') === Puedes cerrar esta ventana."
Read-Host "Presiona Enter para salir"