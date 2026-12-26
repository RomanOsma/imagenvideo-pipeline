# QC de anclaje E1: compara el frame generado con IPAdapter (escena_01_anclaje_ipadapter.png)
# contra la ficha de referencia del personaje (ficha_01_rajar.png) para verificar
# que el anclaje de identidad funciona. Ciclo de la REGLA DE ORO de VRAM:
#   Strata detenido -> LM Studio (modelo de vision) -> Strata rearrancado al final.
# Corre en una ventana desatada; el timeout de OpenCode no puede matar este proceso.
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
FICHA = os.path.join(RAIZ, "assets", "fichas", "ficha_01_rajar.png")
# Argumentos opcionales: argv[1] = frame a verificar, argv[2] = nombre del informe
# (sin argumentos: frame de E1 y su informe por defecto).
FRAME = sys.argv[1] if len(sys.argv) > 1 else os.path.join(RAIZ, "assets", "frames", "escena_01_anclaje_ipadapter.png")
LOG_DIR = os.path.join(RAIZ, "logs")
REPORTE = os.path.join(RAIZ, "produccion", sys.argv[2] if len(sys.argv) > 2 else "qc_anclaje_e1.md")

sys.path.insert(0, os.path.join(".opencode", "skills", "comfy-artista"))
import generar_comfy as gc

LOG_FILE = None


def log(msg):
    print(msg)
    if LOG_FILE is not None:
        LOG_FILE.write(msg + "\n")
        LOG_FILE.flush()


def _modelos_cargados():
    try:
        res = urllib.request.urlopen(f"{LM_URL}/v1/models", timeout=3)
        datos = json.loads(res.read().decode("utf-8"))
        return [m.get("id", "") for m in datos.get("data", [])]
    except Exception:
        return []


def precheck():
    try:
        urllib.request.urlopen(f"{COMFY_URL}/system_stats", timeout=3)
        gc.vaciar_cache_comfy()
        log("[pre] ComfyUI encendido en 8188: cache de VRAM liberada para el QC.")
    except Exception:
        log("[pre] ComfyUI no responde en 8188: continuo.")


def detener_strata():
    log("[1/4] REGLA DE ORO: descargando LM Studio y deteniendo Strata...")
    gc.ejecutar_comando("lms unload --all")
    gc.ejecutar_comando("strata launch --stop")
    gc.esperar_liberacion_ram(min_gb=16.0, max_seg=180)
    log("[OK] Strata detenido y RAM/VRAM liberadas.")


def cargar_vision():
    ids = _modelos_cargados()
    for i in ids:
        if MODELO_VL in i:
            log(f"[2/4] El modelo de vision ya estaba cargado (id: {i}).")
            return i
    log("[2/4] Cargando el modelo de vision en LM Studio...")
    gc.ejecutar_comando(f'lms load "{MODELO_VL}"')
    inicio = time.time()
    while time.time() - inicio < 240:
        time.sleep(3)
        ids = _modelos_cargados()
        for i in ids:
            if MODELO_VL in i:
                log(f"[OK] LM Studio listo con el modelo de vision (id: {i}).")
                return i
        log(f"[...] Esperando carga ({int(time.time() - inicio)}s)...")
    raise RuntimeError("LM Studio no cargo el modelo de vision en 240 s.")


def _b64(ruta):
    with open(ruta, "rb") as fh:
        return base64.b64encode(fh.read()).decode("ascii")


def analizar(model_id):
    texto_prompt = (
        "You are a strict visual QC verifier for an animated film pipeline.\n"
        "IMAGE 1 is the IDENTITY REFERENCE: a character model sheet of 'Rajar', the protagonist, "
        "a lean scruffy black-and-white border collie head on a human body, sharp intelligent eyes, "
        "alert determined posture, 3D Pixar-style cartoon look.\n"
        "IMAGE 2 is the GENERATED FILM FRAME: a crowd scene of cartoon runners with dog heads at the "
        "starting line of a race in a medieval Spanish old town (Caceres), warm golden hour light.\n"
        "Follow these steps IN ORDER:\n"
        "STEP 1: List every character visible in IMAGE 2. For each one, state the apparent dog breed "
        "of its head and the fur colors/pattern you see.\n"
        "STEP 2: Identify which character in IMAGE 2 is the candidate for 'Rajar' "
        "(the black-and-white border collie protagonist). If no character clearly looks like a "
        "border collie, say 'no candidate'.\n"
        "STEP 3: Compare ONLY that candidate's head against IMAGE 1: fur pattern (black-and-white "
        "border collie markings), muzzle shape, eye character, posture. Decide if it is the SAME "
        "identity or a DIFFERENT one. Do not judge style or anatomy here.\n"
        "STEP 4: Only if the identity matches, briefly check IMAGE 2 for style (3D cartoon, "
        "Pixar-style, vibrant colors, warm light, NOT photorealistic) and anatomy (human bodies "
        "with canine heads, no extra limbs or melted faces).\n"
        "OUTPUT FORMAT (exactly these 5 lines, nothing else):\n"
        "PASOS: <2-4 short sentences in Spanish summarizing what you found in steps 1-3>\n"
        "VEREDICTO: <pick exactly one: ANCLADO | DERIVA PARCIAL | DERIVA TOTAL | FALLO ESTILO | FALLO ANATOMIA>\n"
        "MOTIVO: <1-2 concrete sentences about what you actually see, in Spanish>\n"
        "SUGERENCIA: <one concrete correction in Spanish, or 'ninguna'>\n"
        "SCORE: <0-10 integer: 10 = identity fully preserved, 0 = no trace of the reference identity>"
    )
    payload = {
        "model": model_id,
        "messages": [
            {"role": "system", "content": "You verify image identity anchoring. Be strict, concrete and honest."},
            {"role": "user", "content": [
                {"type": "text", "text": texto_prompt},
                {"type": "image_url", "image_url": {"url": f"data:image/png;base64,{_b64(FICHA)}"}},
                {"type": "image_url", "image_url": {"url": f"data:image/png;base64,{_b64(FRAME)}"}},
            ]},
        ],
        "max_tokens": 400,
        "temperature": 0.1,
    }
    for intento in range(1, 4):
        try:
            if intento > 1:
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
            log(f"[...] intento {intento}/3 fallo: {e}")
            time.sleep(6)
    return None, "LM Studio no respondio tras 3 intentos"


def extraer_campo(texto, clave):
    for linea in texto.splitlines():
        l = linea.strip()
        if l.upper().startswith(clave + ":"):
            return l[len(clave) + 1:].strip()
    return ""


def escribir_reporte(texto, error):
    veredicto = "INDETERMINADO" if error else "VER"
    lineas = []
    lineas.append(f"# QC ANCLAJE ({os.path.basename(FRAME)}) - guion 002 (Caceres): IPAdapter sobre SDXL")
    lineas.append("")
    lineas.append(f"Fecha: {time.strftime('%d-dic-2026 %H:%M')} | Referencia: `{FICHA}` | Frame generado: `{FRAME}`")
    lineas.append("")
    if error:
        lineas.append(f"**ERROR**: {error}")
    else:
        lineas.append(f"- VEREDICTO: **{veredicto.upper() if veredicto != 'VER' else extraer_campo(texto, 'VEREDICTO').upper()}**")
        for clave in ["MOTIVO", "SUGERENCIA", "SCORE"]:
            val = extraer_campo(texto, clave)
            if val:
                lineas.append(f"- {clave}: {val}")
        lineas.append("- RESPUESTA CRUDA DEL MODELO (auditoria):")
        for ln in texto.splitlines():
            lineas.append(f"  > {ln}")
    lineas.append("")
    os.makedirs(os.path.dirname(REPORTE), exist_ok=True)
    with open(REPORTE, "w", encoding="utf-8") as fh:
        fh.write("\n".join(lineas))
    log(f"[3/4] Informe escrito en: {REPORTE}")


def _manejar_senal(signum, frame):
    log("[CRITICO] Senal de terminacion; rearrancando Strata antes de morir...")
    try:
        gc.rearrancar_strata()
    except Exception as e:
        print(f"[CRITICO] No se pudo rearrancar Strata: {e}")
    os._exit(1)


signal.signal(signal.SIGTERM, _manejar_senal)
signal.signal(signal.SIGINT, _manejar_senal)


def main():
    global LOG_FILE
    os.makedirs(LOG_DIR, exist_ok=True)
    LOG_FILE = open(os.path.join(LOG_DIR, "qc_anclaje_%s.log" % time.strftime("%Y%m%d_%H%M")), "w", encoding="utf-8")
    log("=== QC ANCLAJE E1 - guion 002 (Caceres) ===")
    if not os.path.exists(FICHA):
        log(f"[ERROR] No existe la ficha de referencia: {FICHA}")
        return
    if not os.path.exists(FRAME):
        log(f"[ERROR] No existe el frame generado: {FRAME}")
        return
    try:
        precheck()
        detener_strata()
        model_id = cargar_vision()
        texto, error = analizar(model_id)
        escribir_reporte(texto, error)
        log("[4/4] Descargando LM Studio y rearrancando Strata (64K)...")
    finally:
        gc.rearrancar_strata()
        LOG_FILE.close()
        LOG_FILE = None
    log(f"=== FIN del QC. Informe en produccion/{os.path.basename(REPORTE)} ===")


if __name__ == "__main__":
    main()