import argparse
import ctypes
import json
import os
import shutil
import signal
import subprocess
import sys
import time
import urllib.request
import urllib.error

# FIX: salida con buffer de lineas. Si el proceso muere desde fuera (timeout de
# OpenCode matando la espera de un video de 30 min), el log queda completo y
# legible en vez del "(no output)" por buffer sin flush del test de ayer.
sys.stdout.reconfigure(line_buffering=True)

COMFY_URL = "http://127.0.0.1:8188"
COMFY_SHARED_DIR = os.path.join(
    os.environ.get("LOCALAPPDATA", os.path.expanduser(r"~\AppData\Local")),
    "Comfy-Desktop",
    "ComfyUI-Shared"
)
COMFY_INPUT_DIR = os.path.join(COMFY_SHARED_DIR, "input")
COMFY_OUTPUT_DIR = os.path.join(COMFY_SHARED_DIR, "output")
FLUJOS_DIR = os.path.join(os.getcwd(), "flujos")


def ejecutar_comando(cmd):
    try:
        subprocess.run(
            cmd,
            shell=True,
            check=False,
            creationflags=subprocess.CREATE_NO_WINDOW,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL
        )
    except Exception:
        pass


def verificar_comfy_activo():
    try:
        urllib.request.urlopen(f"{COMFY_URL}/system_stats", timeout=5)
    except Exception as e:
        raise RuntimeError(
            f"ComfyUI no responde en {COMFY_URL}. Abre ComfyUI Desktop antes de ejecutar este script. Detalle: {e}"
        )


def _memoria_libre_gb():
    class MEMORYSTATUSEX(ctypes.Structure):
        _fields_ = [
            ("dwLength", ctypes.c_ulong),
            ("dwMemoryLoad", ctypes.c_ulong),
            ("ullTotalPhys", ctypes.c_ulonglong),
            ("ullAvailPhys", ctypes.c_ulonglong),
            ("ullTotalPageFile", ctypes.c_ulonglong),
            ("ullAvailPageFile", ctypes.c_ulonglong),
            ("ullTotalVirtual", ctypes.c_ulonglong),
            ("ullAvailVirtual", ctypes.c_ulonglong),
            ("ullAvailExtendedVirtual", ctypes.c_ulonglong),
        ]
    stat = MEMORYSTATUSEX()
    stat.dwLength = ctypes.sizeof(MEMORYSTATUSEX)
    ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(stat))
    return stat.ullAvailPhys / (1024 ** 3)


def _strata_vivo():
    resultado = subprocess.run(
        'tasklist /FI "IMAGENAME eq strata.exe" /NH',
        shell=True, capture_output=True, text=True,
        encoding="utf-8", errors="replace",
        creationflags=subprocess.CREATE_NO_WINDOW
    )
    return "strata.exe" in (resultado.stdout or "")


def esperar_liberacion_ram(min_gb=16.0, max_seg=180):
    """FIX 25-dic (crash de las 14:14, ComfyUI exit code 3): el viejo sleep(2)
    de liberar_vram() era una carrera. Strata ocupa ~18 GB de RAM del sistema
    y 'strata launch --stop' tarda ~30 s en tumbar el motor de verdad. Con solo
    2 s de respiro, ComfyUI ya estaba staged el text encoder gemma-3 de 11.2 GB
    de LTX-2.3 (offload device: cpu) con la RAM fisica agotada: los kernels HIP
    se colgaban, el controlador caducaba (cuadro rojo de AMD Software) y
    ComfyUI moria con exit 3. Ahora se espera a que strata.exe DESAPAREZCA y a
    que la RAM libre supere la meta antes de enviar nada; si no, se aborta con
    un mensaje claro en vez de reventar la GPU."""
    inicio = time.time()
    while time.time() - inicio < max_seg:
        libre = _memoria_libre_gb()
        vivo = _strata_vivo()
        if not vivo and libre >= min_gb:
            print(f"[OK] RAM lista para ComfyUI: {libre:.1f} GB libres y Strata detenido.")
            time.sleep(3)  # respiro para que el driver de AMD termine de liberar la VRAM
            return True
        print(f"[...] Esperando liberacion: Strata vivo={vivo}, RAM libre={libre:.1f} GB (meta {min_gb:.0f} GB)...")
        time.sleep(5)
    raise RuntimeError(
        f"RAM insuficiente tras {max_seg}s: {_memoria_libre_gb():.1f} GB libres (meta {min_gb:.0f} GB). "
        "Cierra programas pesados (panel de Adrenalin, pestanas de Chrome) y reintenta."
    )


def liberar_vram():
    print("[1/4] Liberando VRAM (descargando LM Studio y deteniendo Strata)...")
    ejecutar_comando("lms unload --all")
    ejecutar_comando("strata launch --stop")
    esperar_liberacion_ram()


def vaciar_cache_comfy():
    try:
        req = urllib.request.Request(
            f"{COMFY_URL}/free",
            data=json.dumps({"unload_models": True, "free_memory": True}).encode("utf-8"),
            headers={"Content-Type": "application/json"},
            method="POST"
        )
        urllib.request.urlopen(req, timeout=5)
    except Exception:
        pass


def rearrancar_strata():
    print("[4/4] Limpiando VRAM residual y rearrancando Strata (64K)...")
    ejecutar_comando("lms unload --all")
    vaciar_cache_comfy()
    # Respiro para que el driver de AMD libere la VRAM de ComfyUI (~5 GB con
    # LTX-2 en video) antes de que Strata intente cargar su modelo de 64K.
    time.sleep(5)
    cmd = (
        "strata launch --model compact --family qwen4-35b-a3b "
        "--context 64k --access local --port 8080 --restart"
    )
    subprocess.Popen(
        cmd,
        shell=True,
        creationflags=subprocess.CREATE_NO_WINDOW,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL
    )
    print("Esperando a que Strata termine de cargar en VRAM...")
    for _ in range(30):
        time.sleep(2)
        try:
            # FIX: antes era "http://127.0.0" (URL truncada, siempre fallaba y quemaba 60s)
            urllib.request.urlopen("http://127.0.0.1:8080", timeout=2)
            time.sleep(8)
            print("[OK] Strata listo y respondiendo en el puerto 8080.")
            break
        except Exception:
            pass
    subprocess.Popen(
        "cmd /c timeout /t 10 /nobreak >nul && lms unload --all",
        shell=True,
        creationflags=subprocess.CREATE_NO_WINDOW,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL
    )


def _manejar_senal(signum, frame):
    """Ultima linea de defensa contra un kill externo (p. ej. un timeout que
    asesina al proceso padre): Strata quedaria detenido y ComfyUI con la VRAM
    ocupada. Si el SO entrega la senal como evento de consola, rearrancamos
    Strata antes de morir. Si el kill es un TerminateProcess puro, ningun
    codigo dentro del proceso puede ejecutarse; para ese caso la garantia es
    lanzar los jobs largos en una ventana desatada (ver maraton_nocturno.ps1)."""
    print("[CRITICO] Senal de terminacion recibida; rearrancando Strata antes de salir...")
    try:
        rearrancar_strata()
    except Exception as e:
        print(f"[CRITICO] No se pudo rearrancar Strata: {e}")
    os._exit(1)


# Watchdog best-effort: inofensivo si el SO no entrega estas senales
signal.signal(signal.SIGTERM, _manejar_senal)
signal.signal(signal.SIGINT, _manejar_senal)


def encontrar_nodos_positivos(workflow):
    positivos = set()
    negativos = set()

    for _, node_data in workflow.items():
        inputs = node_data.get("inputs", {})
        if "positive" in inputs and isinstance(inputs["positive"], list) and len(inputs["positive"]) > 0:
            positivos.add(str(inputs["positive"][0]))
        if "negative" in inputs and isinstance(inputs["negative"], list) and len(inputs["negative"]) > 0:
            negativos.add(str(inputs["negative"][0]))

    visitados = set()
    cola = list(positivos)
    while cola:
        nid = cola.pop(0)
        if nid in visitados or nid not in workflow:
            continue
        visitados.add(nid)
        inputs = workflow[nid].get("inputs", {})
        # FIX 26-dic: se anade "positive" al rastreo porque ReferenceMultiLatent
        # (prueba de anclaje multi-referencia con FLUX) expone sus entradas de
        # condicionamiento como "positive"/"negative", no como "conditioning".
        # Sin este fix el prompt de escena no llegaba a CLIPTextEncodeFlux a
        # traves del nodo de referencias (la cadena se cortaba en el nodo ref).
        # El rastreo de NEGATIVOS se mantiene Separado: nunca se sigue "negative"
        # desde la cola de positivos, asi el encoder negativo no recibe el prompt
        # de escena.
        for key in ("conditioning", "guiding", "positive"):
            if key in inputs and isinstance(inputs[key], list) and len(inputs[key]) > 0:
                origen_id = str(inputs[key][0])
                positivos.add(origen_id)
                cola.append(origen_id)

    return positivos, negativos


def inyectar_prompt_en_flujo(workflow, prompt_en, imagen_entrada=None):
    positivos, negativos = encontrar_nodos_positivos(workflow)

    for node_id, node_data in workflow.items():
        inputs = node_data.get("inputs", {})
        class_type = node_data.get("class_type", "")

        if "CLIPTextEncode" in class_type or "TextEncode" in class_type:
            es_positivo = (node_id in positivos) if positivos else (node_id not in negativos)
            if es_positivo:
                if "text" in inputs and isinstance(inputs["text"], str):
                    inputs["text"] = prompt_en
                if "clip_l" in inputs and isinstance(inputs["clip_l"], str):
                    inputs["clip_l"] = prompt_en
                if "t5xxl" in inputs and isinstance(inputs["t5xxl"], str):
                    inputs["t5xxl"] = prompt_en

        if "PrimitiveString" in class_type:
            if "value" in inputs and isinstance(inputs["value"], str):
                inputs["value"] = prompt_en

        if "prompt" in inputs and isinstance(inputs["prompt"], str):
            inputs["prompt"] = prompt_en

        if "seed" in inputs and isinstance(inputs["seed"], int):
            inputs["seed"] = int(time.time() * 1000) % 2147483647
        if "noise_seed" in inputs and isinstance(inputs["noise_seed"], int):
            if inputs["noise_seed"] != 0:
                inputs["noise_seed"] = int(time.time() * 1000) % 2147483647

        if imagen_entrada and class_type == "LoadImage" and "image" in inputs:
            inputs["image"] = imagen_entrada

    return workflow


def esperar_y_recuperar_archivo(prompt_id, ruta_salida, timeout_seg):
    print(f"[3/4] Generando en ComfyUI (esperando renderizado en RX 7800 XT, timeout={timeout_seg}s)...")
    inicio = time.time()
    fallos_red = 0

    while True:
        if time.time() - inicio > timeout_seg:
            raise TimeoutError(f"Se supero el tiempo limite de {timeout_seg}s esperando a ComfyUI.")

        time.sleep(3)
        try:
            res = urllib.request.urlopen(f"{COMFY_URL}/history/{prompt_id}", timeout=10)
            fallos_red = 0
            history = json.loads(res.read().decode("utf-8"))
            if prompt_id in history:
                outputs = history[prompt_id].get("outputs", {})
                for _, node_out in outputs.items():
                    for key in ("images", "gifs", "videos"):
                        if key in node_out and len(node_out[key]) > 0:
                            file_info = node_out[key][0]
                            filename = file_info["filename"]
                            subfolder = file_info.get("subfolder", "")
                            origen = os.path.join(COMFY_OUTPUT_DIR, subfolder, filename)
                            if os.path.exists(origen):
                                os.makedirs(os.path.dirname(os.path.abspath(ruta_salida)), exist_ok=True)
                                shutil.copy2(origen, ruta_salida)
                                print(f"[OK] Archivo guardado en: {ruta_salida}")
                                return True
                raise RuntimeError(f"ComfyUI termino el trabajo pero no se encontro el archivo en {COMFY_OUTPUT_DIR}.")
        except urllib.error.URLError as e:
            fallos_red += 1
            if fallos_red >= 10:
                raise RuntimeError(f"ComfyUI dejo de responder durante la generacion ({e}).")


def main():
    parser = argparse.ArgumentParser(description="Orquestador automatico de VRAM entre Strata, LM Studio y ComfyUI")
    parser.add_argument("--modo", choices=["imagen", "video"], default="imagen", help="Tipo de generacion")
    parser.add_argument("--flujo", default=None, help="Nombre exacto del JSON en flujos/ (ej. sdxl_api.json)")
    parser.add_argument("--prompt", required=True, help="Prompt detallado en ingles")
    parser.add_argument("--imagen", default=None, help="Ruta de imagen de entrada (para modo video)")
    parser.add_argument("--salida", required=True, help="Ruta donde guardar el resultado")
    parser.add_argument("--no-rearrancar-strata", action="store_true", help="No volver a arrancar Strata al terminar")
    parser.add_argument("--timeout", type=int, default=None, help="Tiempo maximo de espera en segundos")
    args = parser.parse_args()

    timeout_efectivo = args.timeout if args.timeout else (300 if args.modo == "imagen" else 2400)
    nombre_flujo = args.flujo if args.flujo else ("flux_api.json" if args.modo == "imagen" else "video_api.json")

    archivo_flujo = os.path.join(FLUJOS_DIR, nombre_flujo)
    if not os.path.exists(archivo_flujo):
        raise FileNotFoundError(f"No se encontro {archivo_flujo}. Verifica que este dentro de la carpeta 'flujos/'.")

    if args.imagen and not os.path.exists(args.imagen):
        raise FileNotFoundError(f"No existe la imagen de entrada: {args.imagen}")

    # 1. Validar que ComfyUI esta encendido ANTES de tocar la VRAM de Strata
    verificar_comfy_activo()

    # 2. Liberar VRAM y asegurar rearranque en finally pase lo que pase
    liberar_vram()
    try:
        nombre_img_comfy = None
        if args.imagen:
            os.makedirs(COMFY_INPUT_DIR, exist_ok=True)
            nombre_img_comfy = os.path.basename(args.imagen)
            shutil.copy2(args.imagen, os.path.join(COMFY_INPUT_DIR, nombre_img_comfy))

        with open(archivo_flujo, "r", encoding="utf-8") as f:
            workflow = json.load(f)

        workflow = inyectar_prompt_en_flujo(workflow, args.prompt, nombre_img_comfy)

        print(f"[2/4] Enviando tarea ({args.modo} -> {nombre_flujo}) a ComfyUI...")
        payload = json.dumps({"prompt": workflow}).encode("utf-8")
        req = urllib.request.Request(
            f"{COMFY_URL}/prompt",
            data=payload,
            headers={"Content-Type": "application/json"},
            method="POST"
        )
        res = urllib.request.urlopen(req, timeout=15)
        prompt_id = json.loads(res.read().decode("utf-8"))["prompt_id"]

        esperar_y_recuperar_archivo(prompt_id, args.salida, timeout_efectivo)
    except Exception as e:
        print(f"[ERROR en ComfyUI]: {e}")
        raise
    finally:
        # FIX: el finally estaba vacio (error de sintaxis); Strata se recupera pase lo que pase
        if not args.no_rearrancar_strata:
            rearrancar_strata()


if __name__ == "__main__":
    main()
