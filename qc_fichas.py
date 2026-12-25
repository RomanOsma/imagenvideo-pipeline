# QC visual de las 7 fichas de la Fase 2 (guion 002, "La Carrera de la Ciudad
# Monumental", Caceres). Ciclo de la REGLA DE ORO de VRAM:
#   Strata detenido -> LM Studio (modelo de vision) hace el QC, 1 imagen por
#   llamada -> Strata rearrancado al final.
# Corre en una ventana desatada (qc_fichas.bat): el timeout de OpenCode no puede
# matar este proceso a mitad. Fuente ASCII por convencion del proyecto (consola
# cp1252); el informe se escribe en UTF-8 explicito.
import base64
import json
import os
import signal
import subprocess
import sys
import time
import urllib.request

sys.stdout.reconfigure(encoding="utf-8", errors="replace", line_buffering=True)

LM_URL = "http://127.0.0.1:1234"
COMFY_URL = "http://127.0.0.1:8188"
MODELO_VL = "qwen2.5-vl-7b-instruct-abliterated"
RAIZ = os.getcwd()
FICHAS_DIR = os.path.join(RAIZ, "assets", "fichas")
LOG_DIR = os.path.join(RAIZ, "logs")
REPORTE = os.path.join(RAIZ, "produccion", "qc_fichas_002.md")

# Reutilizar el orquestador de VRAM del proyecto (esperar_liberacion_ram,
# rearrancar_strata, vaciar_cache_comfy, ejecutar_comando)
sys.path.insert(0, os.path.join(".opencode", "skills", "comfy-artista"))
import generar_comfy as gc

LOG_FILE = None


def log(msg):
    print(msg)
    if LOG_FILE is not None:
        LOG_FILE.write(msg + "\n")
        LOG_FILE.flush()


# --- Checklists de QC (derivados de bibles/estilo.md v4 y bibles/personajes.md) ---
CHECKLIST_PERSONAJE = (
    "- Style is v4 3D cartoon (Pixar-style CGI): vibrant saturated colors, stylized friendly character bodies, warm lighting. NOT photorealistic.\n"
    "- Format: an upright human body wearing the head of the dog breed (never a realistic animal-shaped dog).\n"
    "- Natural human proportions: the body below the neck is human anatomy; the canine head sits naturally on human shoulders.\n"
    "- The dog head is breed-accurate per the signature: fur pattern and colors, ears, muzzle, eyes.\n"
    "- Consistent identity across the 4 views (front, side, three-quarter, back).\n"
    "- No anatomy defects: no extra limbs, no duplicated faces, no melted or distorted features.\n"
    "- Neutral model-sheet background (no scene, no crowd, no props)."
)
CHECKLIST_LOCACION = (
    "- Style is v4 3D cartoon (Pixar-style CGI): vibrant saturated colors, warm golden hour glow. NOT photorealistic.\n"
    "- Recognizable old-town Caceres (UNESCO) landmarks: stone arcades of the main plaza, medieval stone tower above red-tiled roofs, narrow cobblestone streets, whitewashed facades with stone-framed windows, stone palace-fortress facades with heraldic shields, gothic stone arch with heraldic carvings.\n"
    "- No people anywhere in the image.\n"
    "- Clean location model-sheet composition (single coherent view of the old town).\n"
    "- No building deformations: no floating towers, no broken facades, no illegible text."
)

# --- Las 7 fichas con sus firmas visuales (bibles/personajes.md y bibles/escenarios.md) ---
FICHAS = [
    {"archivo": "ficha_01_rajar.png", "nombre": "Rajar (border collie, protagonista)", "tipo": "personaje",
     "firma": "a lean scruffy black-and-white border collie with sharp intelligent eyes and an alert determined posture"},
    {"archivo": "ficha_02_granate.png", "nombre": "Granate (english mastiff, rival)", "tipo": "personaje",
     "firma": "a massive dark english mastiff with a broad chest, heavy jowls and a scarred eyebrow, arrogant imposing stance"},
    {"archivo": "ficha_03_flecha.png", "nombre": "Flecha (galgo espanol, velocidad)", "tipo": "personaje",
     "firma": "a slender fawn greyhound with elegant long legs and tense lean muscle, sleek athletic build"},
    {"archivo": "ficha_04_boreal.png", "nombre": "Boreal (husky siberiano, wildcard)", "tipo": "personaje",
     "firma": "a blue-eyed siberian husky with white and grey fur and a thick mane, mischievous playful grin"},
    {"archivo": "ficha_05_manchas.png", "nombre": "Manchas (beagle, informador)", "tipo": "personaje",
     "firma": "a tricolor beagle with floppy ears and a curious nose, sniffing the ground eagerly"},
    {"archivo": "ficha_06_chispas.png", "nombre": "Chispas (jack russell terrier, sidekick)", "tipo": "personaje",
     "firma": "a small wiry white jack russell terrier with brown patches and an energetic lively posture"},
    {"archivo": "loc_c1_caceres.png", "nombre": "LOC-C1 casco antiguo de Caceres (UNESCO)", "tipo": "localizacion",
     "firma": "UNESCO World Heritage medieval Spanish old town in 3D cartoon style, narrow cobblestone streets, whitewashed facades with stone-framed windows, stone palace-fortress facades with heraldic shields, medieval stone towers above red-tiled roofs, stone arcades of the main plaza, vibrant saturated colors, warm golden hour glow"},
]

CATEGORIAS = ["DERIVA DETECTADA", "FALLO DE COMPOSICION", "FALLO DE RAZA",
              "FALLO ESTILO", "FALLO ANATOMIA", "APROBADO"]


def _modelos_cargados():
    try:
        res = urllib.request.urlopen(f"{LM_URL}/v1/models", timeout=3)
        datos = json.loads(res.read().decode("utf-8"))
        return [m.get("id", "") for m in datos.get("data", [])]
    except Exception:
        return []


def precheck():
    # ComfyUI no se usa en el QC, pero si esta encendido liberamos su cache de
    # VRAM para que el modelo de vision tenga los 16 GB despejados.
    try:
        urllib.request.urlopen(f"{COMFY_URL}/system_stats", timeout=3)
        gc.vaciar_cache_comfy()
        log("[pre] ComfyUI encendido en 8188: cache de VRAM liberada para el QC.")
    except Exception:
        log("[pre] ComfyUI no responde en 8188 (no se usa en el QC): continuo.")


def detener_strata():
    log("[1/5] REGLA DE ORO: descargando LM Studio y deteniendo Strata...")
    gc.ejecutar_comando("lms unload --all")
    gc.ejecutar_comando("strata launch --stop")
    gc.esperar_liberacion_ram(min_gb=16.0, max_seg=180)
    log("[OK] Strata detenido y RAM/VRAM liberadas.")


def cargar_vision():
    ids = _modelos_cargados()
    for i in ids:
        if MODELO_VL in i:
            log(f"[2/5] El modelo de vision ya estaba cargado en LM Studio (id: {i}).")
            return i
    log("[2/5] Cargando el modelo de vision en LM Studio (lms load)...")
    gc.ejecutar_comando(f'lms load "{MODELO_VL}"')
    inicio = time.time()
    while time.time() - inicio < 240:
        time.sleep(3)
        ids = _modelos_cargados()
        for i in ids:
            if MODELO_VL in i:
                log(f"[OK] LM Studio listo con el modelo de vision (id: {i}).")
                return i
        log(f"[...] Esperando carga del modelo ({int(time.time() - inicio)}s)...")
    raise RuntimeError("LM Studio no cargo el modelo de vision en 240 s. Revisa 'lms ps'.")


def analizar_ficha(model_id, ficha):
    ruta = os.path.join(FICHAS_DIR, ficha["archivo"])
    if not os.path.exists(ruta):
        return None, f"no existe el archivo {ruta}"
    with open(ruta, "rb") as fh:
        b64 = base64.b64encode(fh.read()).decode("ascii")
    if ficha["tipo"] == "personaje":
        checklist = CHECKLIST_PERSONAJE
        image_type = "character turnaround model sheet with 4 views (front, side, three-quarter, back)"
    else:
        checklist = CHECKLIST_LOCACION
        image_type = "location model sheet (no people)"
    texto_prompt = (
        "You are a strict visual QC verifier for an animated film pipeline.\n"
        f"IMAGE TYPE: {image_type}\n"
        f"EXPECTED VISUAL SIGNATURE: {ficha['firma']}\n"
        "CHECKLIST (verify every point):\n" + checklist + "\n"
        "OUTPUT FORMAT (exactly these 3 lines, nothing else):\n"
        "VEREDICTO: <pick exactly one: APROBADO | DERIVA DETECTADA | FALLO ANATOMIA | FALLO ESTILO | FALLO DE RAZA | FALLO DE COMPOSICION>\n"
        "MOTIVO: <1-2 concrete sentences about what you actually see, in Spanish>\n"
        "SUGERENCIA: <one concrete prompt correction in Spanish, or 'ninguna'>"
    )
    payload = {
        "model": model_id,
        "messages": [
            {"role": "system", "content": "You verify images against visual signatures. Be strict, concrete and honest. Never invent details you cannot see."},
            {"role": "user", "content": [
                {"type": "text", "text": texto_prompt},
                {"type": "image_url", "image_url": {"url": f"data:image/png;base64,{b64}"}},
            ]},
        ],
        "max_tokens": 400,
        "temperature": 0.1,
    }
    for intento in range(1, 4):
        try:
            if intento > 1:
                # Recuperacion: si el TTL de 1 min de LM Studio lo descargo entre
                # llamadas, lo recargamos antes de reintentar.
                gc.ejecutar_comando(f'lms load "{MODELO_VL}"')
            req = urllib.request.Request(
                f"{LM_URL}/v1/chat/completions",
                data=json.dumps(payload).encode("utf-8"),
                headers={"Content-Type": "application/json"},
                method="POST",
            )
            res = urllib.request.urlopen(req, timeout=240)
            datos = json.loads(res.read().decode("utf-8"))
            texto = datos["choices"][0]["message"]["content"].strip()
            if not texto:
                raise RuntimeError("respuesta vacia del modelo")
            return texto, None
        except Exception as e:
            log(f"[...] intento {intento}/3 fallo ({ficha['archivo']}): {e}")
            time.sleep(6)
    return None, "LM Studio no respondio tras 3 intentos"


def parsear_veredicto(texto):
    up = texto.upper()
    for linea in up.splitlines():
        if "VEREDICTO" in linea:
            for cat in CATEGORIAS:
                if cat in linea:
                    return cat
    for cat in CATEGORIAS:  # respaldo: primera categoria presente en el texto
        if cat in up:
            return cat
    return "INDETERMINADO"


def extraer_campo(texto, clave):
    for linea in texto.splitlines():
        l = linea.strip()
        if l.upper().startswith(clave + ":"):
            return l[len(clave) + 1:].strip()
    return ""


def qc_todos(model_id, lista):
    resultados = []
    total = len(lista)
    for i, f in enumerate(lista, 1):
        log(f"[3/5] ({i}/{total}) Analizando {f['archivo']} - {f['nombre']}...")
        texto, error = analizar_ficha(model_id, f)
        veredicto = "INDETERMINADO" if error else parsear_veredicto(texto)
        resultados.append({
            "archivo": f["archivo"],
            "nombre": f["nombre"],
            "tipo": f["tipo"],
            "firma": f["firma"],
            "veredicto": veredicto,
            "motivo": extraer_campo(texto or "", "MOTIVO"),
            "sugerencia": extraer_campo(texto or "", "SUGERENCIA"),
            "raw": texto or f"ERROR: {error}",
        })
        log(f"    -> {veredicto}")
        time.sleep(2)  # mantener vivo el modelo (TTL de 1 min de LM Studio)
    return resultados


def escribir_reporte(resultados):
    n_aprobados = sum(1 for r in resultados if r["veredicto"] == "APROBADO")
    total = len(resultados)
    lineas = []
    lineas.append("# QC FICHAS - FASE 2, guion 002 \"La Carrera de la Ciudad Monumental\" (C\u00e1ceres)")
    lineas.append("")
    lineas.append(f"Fecha: {time.strftime('%d-dic-2026 %H:%M')} | M\u00e9todo: `qc_fichas.py` (ciclo regla de oro: Strata off -> LM Studio vision -> Strata on) | Modelo: `{MODELO_VL}`, 1 imagen por llamada.")
    lineas.append("")
    lineas.append("## Veredictos por ficha")
    for i, r in enumerate(resultados, 1):
        lineas.append(f"### {i}. `{r['archivo']}` - {r['nombre']}")
        lineas.append(f"- FIRMA ESPERADA: `{r['firma']}`")
        lineas.append(f"- VEREDICTO: **{r['veredicto']}**")
        if r["motivo"]:
            lineas.append(f"- MOTIVO: {r['motivo']}")
        if r["sugerencia"]:
            lineas.append(f"- SUGERENCIA: {r['sugerencia']}")
        lineas.append("- RESPUESTA CRUDA DEL MODELO (auditoria):")
        for ln in r["raw"].splitlines():
            lineas.append(f"  > {ln}")
        lineas.append("")
    lineas.append("## Tabla resumen")
    lineas.append("| Ficha | Nombre | Veredicto |")
    lineas.append("|---|---|---|")
    for r in resultados:
        lineas.append(f"| `{r['archivo']}` | {r['nombre']} | {r['veredicto']} |")
    lineas.append("")
    lineas.append("## Veredicto global")
    if n_aprobados == total:
        lineas.append(f"**{n_aprobados}/{total} APROBADO**: las 7 fichas pasan a la PUERTA DE USUARIO de la Fase 2.")
    else:
        fallos = [r["nombre"] for r in resultados if r["veredicto"] != "APROBADO"]
        lineas.append(f"**{n_aprobados}/{total} APROBADO**. Fallos en: {', '.join(fallos)}. Bucle de correccion con el director antes de la puerta de usuario.")
    lineas.append("")
    os.makedirs(os.path.dirname(REPORTE), exist_ok=True)
    with open(REPORTE, "w", encoding="utf-8") as fh:
        fh.write("\n".join(lineas))
    log(f"[4/5] Informe de QC escrito en: {REPORTE}")


def _manejar_senal(signum, frame):
    # Defensa contra un kill externo: Strata no puede quedar detenido.
    log("[CRITICO] Senal de terminacion recibida; rearrancando Strata antes de morir...")
    try:
        gc.rearrancar_strata()
    except Exception as e:
        print(f"[CRITICO] No se pudo rearrancar Strata: {e}")
    os._exit(1)


signal.signal(signal.SIGTERM, _manejar_senal)
signal.signal(signal.SIGINT, _manejar_senal)


def main():
    global LOG_FILE, REPORTE
    # Filtro opcional por nombre de archivo (ej.: py qc_fichas.py loc_c1_caceres.png)
    # para re-verificar una sola ficha tras una regeneracion. Sin argumentos: las 7.
    filtro = sys.argv[1].lower() if len(sys.argv) > 1 else ""
    if filtro:
        seleccion = [f for f in FICHAS if filtro in f["archivo"].lower()]
        if not seleccion:
            log(f"[ERROR] El filtro '{filtro}' no coincide con ninguna ficha de la lista.")
            return
        FICHAS[:] = seleccion
        base = filtro.replace(".png", "")
        REPORTE = os.path.join(RAIZ, "produccion", f"qc_fichas_002_{base}_retest.md")
    os.makedirs(LOG_DIR, exist_ok=True)
    LOG_FILE = open(os.path.join(LOG_DIR, "qc_fichas_%s.log" % time.strftime("%Y%m%d_%H%M")), "w", encoding="utf-8")
    log("=== QC FICHAS FASE 2 - guion 002 (Caceres) ===")
    log("Ciclo regla de oro: Strata off -> LM Studio vision (1 imagen/llamada) -> Strata on.")
    try:
        precheck()
        detener_strata()
        model_id = cargar_vision()
        resultados = qc_todos(model_id, FICHAS)
        escribir_reporte(resultados)
        log("[5/5] Descargando LM Studio y rearrancando Strata (64K)...")
    finally:
        # Strata SIEMPRE vuelve, pase lo que pase (mismo patron que generar_comfy.py)
        gc.rearrancar_strata()
        LOG_FILE.close()
        LOG_FILE = None
    log("=== FIN del QC. Informe en produccion/qc_fichas_002.md ===")


if __name__ == "__main__":
    main()
