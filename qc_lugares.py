# QC de las 5 imagenes "cartoon de Caceres" generadas con nano banana online por
# el usuario (assets/lugares/image_*.jpeg, 25-dic 23:18-23:23). Objetivo: validar
# que son estilo cartoon (no fotorrealistas), que representan el casco antiguo de
# Caceres y que no tienen artefactos, para poder usarlas como ancla visual de la
# ficha LOC-C1 y de los frames de las 6 escenas del guion 002.
# Ciclo regla de oro de VRAM: Strata detenido -> LM Studio (modelo de vision,
# 1 imagen por llamada) -> Strata rearrancado. Ventana desatada (qc_lugares.bat).
import base64
import json
import os
import signal
import sys
import time
import urllib.request

sys.stdout.reconfigure(encoding="utf-8", errors="replace", line_buffering=True)

LM_URL = "http://127.0.0.1:1234"
COMFY_URL = "http://127.0.0.1:8188"
MODELO_VL = "qwen2.5-vl-7b-instruct-abliterated"
RAIZ = os.getcwd()
LUGARES_DIR = os.path.join(RAIZ, "assets", "lugares")
LOG_DIR = os.path.join(RAIZ, "logs")
REPORTE = os.path.join(RAIZ, "produccion", "qc_lugares_nanobanana.md")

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


CHECKLIST = (
    "- The image is a CARTOON / ILLUSTRATION (stylized 3D cartoon or painterly cartoon): "
    "vibrant saturated colors, soft rounded shapes, warm lighting. It must NOT look like a "
    "photograph: no photographic realism, no lens grain, no realistic texture detail.\n"
    "- It depicts recognizable architecture of the old town of Caceres (Spain, UNESCO): "
    "stone arcades, medieval stone towers, whitewashed facades with stone-framed windows, "
    "palace facades with heraldic shields, cobblestone streets, red-tiled roofs.\n"
    "- No people anywhere in the image.\n"
    "- No visual artifacts: no garbled text or watermarks, no melted or duplicated "
    "buildings, no seams or cut-off fragments."
)

CATEGORIAS = ["FALLO ESTILO", "FALLO IDENTIDAD", "FALLO ARTEFACTOS", "APROBADO"]

TEXTO_PROMPT = (
    "You are a strict visual QC verifier for an animated film pipeline.\n"
    "IMAGE TYPE: cartoon-style location photo of the old town of Caceres (Spain), "
    "generated with an online image model; it will be used as visual anchor for scene "
    "frames of a 3D cartoon (Pixar-style) short film about a dog race.\n"
    "CHECKLIST (verify every point):\n" + CHECKLIST + "\n"
    "OUTPUT FORMAT (exactly these 4 lines, nothing else):\n"
    "VEREDICTO: <pick exactly one: APROBADO | FALLO ESTILO | FALLO IDENTIDAD | FALLO ARTEFACTOS>\n"
    "MOTIVO: <1-2 concrete sentences about what you actually see, in Spanish>\n"
    "DESCRIPCION: <what landmark or view this image shows, in Spanish, max 15 words>\n"
    "SUGERENCIA: <one concrete note for the director, or 'ninguna'>"
)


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


def analizar_imagen(model_id, nombre, ruta):
    with open(ruta, "rb") as fh:
        b64 = base64.b64encode(fh.read()).decode("ascii")
    payload = {
        "model": model_id,
        "messages": [
            {"role": "system", "content": "You verify images against visual requirements. Be strict, concrete and honest. Never invent details you cannot see."},
            {"role": "user", "content": [
                {"type": "text", "text": TEXTO_PROMPT},
                {"type": "image_url", "image_url": {"url": f"data:image/jpeg;base64,{b64}"}},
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
            log(f"[...] intento {intento}/3 fallo ({nombre}): {e}")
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


def qc_todos(model_id, archivos):
    resultados = []
    total = len(archivos)
    for i, nombre in enumerate(archivos, 1):
        ruta = os.path.join(LUGARES_DIR, nombre)
        log(f"[3/5] ({i}/{total}) Analizando {nombre}...")
        texto, error = analizar_imagen(model_id, nombre, ruta)
        veredicto = "INDETERMINADO" if error else parsear_veredicto(texto)
        resultados.append({
            "archivo": nombre,
            "veredicto": veredicto,
            "motivo": extraer_campo(texto or "", "MOTIVO"),
            "descripcion": extraer_campo(texto or "", "DESCRIPCION"),
            "sugerencia": extraer_campo(texto or "", "SUGERENCIA"),
            "raw": texto or f"ERROR: {error}",
        })
        extra = f" | {resultados[-1]['descripcion']}" if resultados[-1]["descripcion"] else ""
        log(f"    -> {veredicto}{extra}")
        time.sleep(2)  # mantener vivo el modelo (TTL de 1 min de LM Studio)
    return resultados


def escribir_reporte(resultados):
    n_ok = sum(1 for r in resultados if r["veredicto"] == "APROBADO")
    total = len(resultados)
    lineas = []
    lineas.append("# QC LUGARES — imágenes cartoon de Cáceres (nano banana online, guion 002)")
    lineas.append("")
    lineas.append(f"Fecha: {time.strftime('%d-dic-2026 %H:%M')} | Método: `qc_lugares.py` (ciclo regla de oro: Strata off → LM Studio vision → Strata on) | Modelo: `{MODELO_VL}`, 1 imagen por llamada.")
    lineas.append("")
    lineas.append("Objetivo: validar que estas imágenes sirvan como ancla visual cartoon de la localización LOC-C1 (casco antiguo de Cáceres) para los frames de las 6 escenas. Contexto: la ficha LOC-C1 generada con FLUX quedó FALLO ESTILO dos veces (fotorrealista); FLUX está sesgado a lo fotográfico.")
    lineas.append("")
    lineas.append("## Veredictos por imagen")
    for i, r in enumerate(resultados, 1):
        lineas.append(f"### {i}. `{r['archivo']}`")
        lineas.append(f"- VEREDICTO: **{r['veredicto']}**")
        if r["descripcion"]:
            lineas.append(f"- DESCRIPCION: {r['descripcion']}")
        if r["motivo"]:
            lineas.append(f"- MOTIVO: {r['motivo']}")
        if r["sugerencia"]:
            lineas.append(f"- SUGERENCIA: {r['sugerencia']}")
        lineas.append("- RESPUESTA CRUDA DEL MODELO (auditoría):")
        for ln in r["raw"].splitlines():
            lineas.append(f"  > {ln}")
        lineas.append("")
    lineas.append("## Tabla resumen")
    lineas.append("| Imagen | Veredicto | Qué muestra |")
    lineas.append("|---|---|---|")
    for r in resultados:
        lineas.append(f"| `{r['archivo']}` | {r['veredicto']} | {r['descripcion'] or '—'} |")
    lineas.append("")
    lineas.append("## Veredicto global y propuesta")
    aprobados = [r for r in resultados if r["veredicto"] == "APROBADO"]
    if aprobados:
        lineas.append(f"**{len(aprobados)}/{total} APROBADAS**. Candidatas a sustituir la ficha LOC-C1 actual (fotorrealista con FLUX):")
        for r in aprobados:
            lineas.append(f"- `{r['archivo']}` — {r['descripcion'] or 'sin descripción'}")
        lineas.append("Propuesta: elegir la que muestre más hitos de Cáceres → copiarla a `assets/fichas/loc_c1_caceres.png` → re-QC de la ficha → puerta de usuario de la Fase 2.")
    else:
        lineas.append(f"**0/{total} APROBADAS**. Ninguna candidata a LOC-C1 aún; seguir con la vía local (FLUX con prompt cartoon reforzado o construir un flujo img2img desde las fotos reales de Google Earth).")
    lineas.append("")
    os.makedirs(os.path.dirname(REPORTE), exist_ok=True)
    with open(REPORTE, "w", encoding="utf-8") as fh:
        fh.write("\n".join(lineas))
    log(f"[4/5] Informe de QC escrito en: {REPORTE}")


def _manejar_senal(signum, frame):
    # Defensa contra un kill externo: Strata no puede quedar detenido.
    log("[CRITICO] Señal de terminación recibida; rearrancando Strata antes de morir...")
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
    LOG_FILE = open(os.path.join(LOG_DIR, "qc_lugares_%s.log" % time.strftime("%Y%m%d_%H%M")), "w", encoding="utf-8")
    log("=== QC LUGARES — imágenes cartoon de Cáceres (nano banana) ===")
    log("Ciclo regla de oro: Strata off -> LM Studio vision (1 imagen/llamada) -> Strata on.")
    try:
        precheck()
        detener_strata()
        model_id = cargar_vision()
        archivos = sorted(f for f in os.listdir(LUGARES_DIR)
                          if f.lower().endswith((".jpeg", ".jpg")))
        if not archivos:
            log("[ERROR] No hay imágenes .jpeg/.jpg en assets/lugares. Aborto (Strata se rearranca).")
            return
        log(f"[pre] {len(archivos)} imágenes a validar: {', '.join(archivos)}")
        resultados = qc_todos(model_id, archivos)
        escribir_reporte(resultados)
        log("[5/5] Descargando LM Studio y rearrancando Strata (64K)...")
    finally:
        # Strata SIEMPRE vuelve, pase lo que pase (mismo patrón que generar_comfy.py)
        gc.rearrancar_strata()
        LOG_FILE.close()
        LOG_FILE = None
    log("=== FIN del QC de lugares. Informe en produccion/qc_lugares_nanobanana.md ===")


if __name__ == "__main__":
    main()
