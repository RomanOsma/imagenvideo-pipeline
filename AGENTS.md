# CONTEXTO DE ARQUITECTURA LOCAL — PROYECTO IMAGENVIDEO

## 0. REGLA DE ORO DE IDIOMA
- **SIEMPRE hablar con el usuario en ESPAÑOL**: reportes, explicaciones, preguntas, propuestas, resúmenes y todo el texto visible en la conversación. El usuario es novato en cinematografía y no quiere leer inglés en la conversación.
- Excepción técnica: los **prompts de generación** (FLUX/SDXL/LTX-2 vía `generar_comfy.py`) se escriben SIEMPRE en **inglés** (mejor calidad del modelo), pero su traducción al español se reporta en la conversación.
- Los documentos internos del proyecto (bibles, guiones, investigaciones, trackers) se redactan en español; solo las FIRMAS VISUALES de los prompts van en inglés dentro de esos documentos.

## 1. Hardware y Reparto de Recursos
- **Equipo:** Workstation Windows con GPU **AMD Radeon RX 7800 XT (16 GB VRAM)** y **32 GB RAM**.
- **Regla de Oro de VRAM:** Los 16 GB de VRAM son compartidos de forma exclusiva. Nunca pueden estar cargados al mismo tiempo los modelos grandes de lenguaje y los modelos de generación multimedia de ComfyUI.

## 2. Motores Activos y Puertos
1. **Strata (`http://127.0.0.1:8080`):**
   - Modelo principal: `qwen4-35b-a3b-compact` (64K contexto).
   - Rol: Agente `Coordinator`, `Planner`, `Implementer` y `Reviewer` en OpenCode (programación, arquitectura y orquestación).
2. **LM Studio (`127.0.0.1:1234`):**
   - Modelo: `qwen2.5-vl-7b-instruct-abliterated` (configurado con auto-unload JIT a 1 minuto).
   - Rol: Agente `Artista` y comando `/comfy-artista` (visión multimodal, redacción creativa sin bloqueos y lanzamiento de generación multimedia).
   - **CUÁNDO ARRANCAR LM STUDIO (regla de oro del usuario, 25-dic):** solo cuando sea necesario: (1) el usuario pide contenido que requiera el modelo sin censura (erótico, político, etc.), o (2) la tarea exige VER imágenes (QC de fichas/frames/clips), porque Strata es solo de texto y no tiene visión. El resto del tiempo Strata trabaja y LM Studio queda apagado. Cuando se use para visión o sin censura se aplica el ciclo completo de la regla de oro de VRAM: Strata detenido (puerta de RAM ≥16 GB) → trabajo → Strata rearrancado.
3. **ComfyUI Desktop (`http://127.0.0.1:8188`):**
   - Motor de renderizado local con flujos API guardados en `D:\proyectos\ImagenVideo\flujos\`:
     - `flux_api.json`: FLUX.1 Schnell (generación de imágenes de máxima calidad fotorrealista y texto legible, ~20-25s por imagen).
     - `sdxl_api.json`: SDXL (ilustración rápida, cómic y borradores, ~8-12s por imagen).
     - `video_api.json`: LTX-2.3 Image-to-Video (animación de imágenes a clips de vídeo de ~9s, ~25-30 min por clip).

## 3. Orquestador Automático de VRAM (`generar_comfy.py`)
Ubicado en `.opencode/skills/comfy-artista/generar_comfy.py`. Gestiona automáticamente todo el ciclo sin intervención manual:
1. **Liberación previa:** Descarga LM Studio (`lms unload --all`) y detiene Strata (`strata launch --stop`) para dejar los 16 GB de VRAM limpios. Desde el 25-dic (FIX del crash de las 14:14: ComfyUI exit 3 + timeout del controlador HIP) esta liberación lleva una **puerta de RAM** (`esperar_liberacion_ram`): polling cada 5 s hasta que `strata.exe` desaparezca Y la RAM física libre sea ≥16 GB (máx. 180 s); si no se alcanza, aborta con mensaje claro en vez de enviar el prompt. El viejo `time.sleep(2)` era una carrera: Strata (≈18 GB de RAM) no había muerto cuando ComfyUI empezaba a staged el text encoder gemma-3 de 11.2 GB de LTX-2.3 con `offload device: cpu` → RAM agotada → kernels HIP colgados → cuadro rojo de AMD Software → ComfyUI muerto.
2. **Inyección y envío:** Lee el flujo JSON correspondiente de `flujos/`, inyecta el prompt en inglés (soportando nodos `CLIPTextEncode`, `TextEncode` y `PrimitiveString`), genera semilla aleatoria y lo envía a la API de ComfyUI.
3. **Recuperación:** Espera el renderizado, copia el resultado desde `ComfyUI-Shared\output` a la ruta indicada en `D:\proyectos\ImagenVideo\assets\`.
4. **Restauración:** Vacía la caché de ComfyUI (`/free`), espera 5 segundos a que el driver de AMD libere la VRAM, rearranca Strata en 64K en segundo plano (`CREATE_NO_WINDOW`), espera a que el puerto `8080` esté activo y programa una limpieza retardada de LM Studio a los 10 segundos.

## 4. Comandos y Reglas Operativas en OpenCode
- **POLÍTICA DE GENERACIÓN (cambio del director, 26-dic): LOCAL POR DEFECTO, NUBE SOLO SI ES NECESARIO Y SIEMPRE CON PERMISO PREVIO.** El proyecto nació de la necesidad de generar imágenes/vídeos para otros proyectos del usuario (varios proyectos de "sistema solar", bases con agentes y estructura), así que el agente debe estar preparado para recurrir a cualquiera de los dos canales bajo demanda:
  - **Lo pequeño (imágenes puntuales, borradores, frames de prueba):** SIEMPRE local vía `shell` → `py .opencode/skills/comfy-artista/generar_comfy.py` (FLUX/SDXL/LTX-2 en la RX 7800 XT). No usar la nube sin preguntar.
  - **Lo grande/pesado o cuando local no alcanza:** se PUEDE usar servicios online (p. ej. `tools.generate_image` / `tools.generate_video` o APIs web), pero OBLIGATORIAMENTE: (1) detectar que la tarea no es viable o es lenta/costosa en local, (2) **PREGUNTAR SIEMPRE al director antes de lanzar nada en la nube** (qué servicio, qué se genera, coste), (3) solo lanzar tras su confirmación explícita. Nunca en automático.
  - La pregunta al director va en español y reporta en inglés el prompt de generación que se enviaría (con su traducción).
- **Atajo directo:** El comando `/comfy-artista` (definido en `.opencode/commands/comfy-artista.md`) enruta directamente al agente `Artista` y traduce la petición al inglés antes de lanzar el script.
- **Lotes múltiples (`.ps1`):** Cuando se piden varias imágenes o vídeos seguidos en un script PowerShell, se debe pasar el flag `--no-rearrancar-strata` en todas las llamadas excepto en la última, para no reiniciar Strata entre medias.
- **Modo Vídeo:** Nunca mezclar `--flujo sdxl_api.json` cuando se usa `--modo video` (en modo vídeo debe usar siempre `video_api.json` por defecto).

## 5. Robustez de Jobs Largos y Maratón Nocturno
- **Kill externo:** el timeout del shell de OpenCode puede matar a `generar_comfy.py` a mitad de un vídeo (exit 143): ni el `finally` ni el `atexit` se ejecutan y Strata queda detenido. Defensas en el script (24-dic-2026):
  - Salida sin buffer (`sys.stdout.reconfigure(line_buffering=True)`): el log queda completo y legible aunque maten el proceso.
  - Watchdog de señales `SIGTERM`/`SIGINT` (`_manejar_senal`): si el SO las entrega como evento de consola, rearranca Strata antes de morir (best-effort; un `TerminateProcess` puro no es interceptable desde dentro del proceso).
  - **No usar `cmd /c start /b`** para lanzar Strata: el patrón correcto es `subprocess.Popen(..., CREATE_NO_WINDOW)`. El problema real era que el script moría en el paso `[3/4]`, así que la función `[4/4]` (`rearrancar_strata`) nunca se ejecutaba, de igual modo que se lance Strata dentro de ella.
- **Ubicación de scripts (reorganización 26-dic):** TODOS los scripts operativos (.ps1, .bat y las herramientas .py: `qc_fichas.py`, `qc_lugares.py`, `qc_anclaje_e1.py`, `limpiar_lugares.py`) viven en la carpeta `scripts\`. La raíz del proyecto solo contiene `AGENTS.md`, `.gitignore` y `opencode.json`. Los .py usan `RAIZ = os.getcwd()`, SIEMPRE lanzarlos con el CWD en la raíz del proyecto (`cd /d "%~dp0.."` en los .bat, o CWD = raíz al llamarlos). Los .ps1 se auto-localizan subiendo DOS niveles desde `scripts\` hasta la raíz.
- **Maratón nocturno (`scripts\maraton_nocturno.ps1` + `scripts\maraton.bat`):** para lotes largos (vídeos LTX-2 de 25-40 min cada uno) usar SIEMPRE una ventana desatada de Windows, fuera del timeout de OpenCode:
  - Lista de jobs en el bloque `$tareas` del `.ps1`: una línea por tarea con `@{ modo; prompt; salida; imagen }`. Los prompts van en inglés con continuidad fija de personajes/estilo mediante las variables `$HERO`, `$RIVAL` y `$ESTILO` (concatenación `"texto" + $ESTILO`). El script se auto-localiza a la raíz (`generar_comfy.py` resuelve `flujos/` y `assets/` relativas al CWD).
  - Log con timestamps en `logs\maraton_<fecha>.log` (gitignoreado); entre tareas usa `--no-rearrancar-strata` (regla de la sección 4); al final verifica y repara Strata (puerto 8080) y libera la VRAM de ComfyUI.
  - Pre-check de ComfyUI (puerto 8188) antes de tocar la VRAM y antes de cada tarea; si ComfyUI cae a mitad del maratón se abortan las tareas restantes y se pasa al resumen final. Si falta la imagen de entrada de un vídeo, se marca `[SKIP]` y continua.
  - El `.ps1` es ASCII puro (PS 5.1 lo lee como ANSI/cp1252): sin tildes, sin guiones largos `—`, y sin usar `$args` (variable automática; se usa `$pyArgs`).
- **Recuperación de vídeos huérfanos:** si un job se mató a mitad, comprobar `%LOCALAPPDATA%\Comfy-Desktop\ComfyUI-Shared\output\` (subcarpeta `video\`): ComfyUI a veces termina el render aunque el cliente muera; copiar el `.mp4` a `assets\` antes de regenerar.

## 6. Regla de Ejecución Autónoma (Vídeos y Lotes Largos)
- **Ejecución directa:** cuando el usuario pida generar uno o varios vídeos (`--modo video`) o un lote largo de imágenes/vídeos (maratón), el agente NO debe pedirle que haga doble clic manualmente: rellena el bloque `$tareas` en `maraton_nocturno.ps1` y lo ejecuta DIRECTAMENTE en una ventana independiente de Windows mediante `Start-Process`, para que el timeout del shell de OpenCode no interrumpa el renderizado.
- **Comando estándar (con el CWD en la raíz del proyecto):**
  `Start-Process cmd.exe -ArgumentList '/c', 'timeout /t 30 /nobreak & scripts\maraton.bat'`
  El retardo de 30 s es OBLIGATORIO: el primer job del maratón detiene Strata, que es el backend de inferencia del propio agente, y sin retardo la respuesta final del agente se cortaría a mitad. `Start-Process` devuelve el control de inmediato y el maratón sigue vivo en su ventana propia (el `.bat` termina con `pause`, así que la ventana queda abierta con el log visible).
- **Requisitos previos:** ComfyUI Desktop abierto y respondiendo en el puerto 8188 (el script lo verifica y aborta si no). Tras lanzar, el agente avisa al usuario con la ruta del log (`logs\maraton_*.log`), el número de tareas y la duración estimada; durante el maratón Strata queda detenido (regla de oro de VRAM) y el agente no puede responder hasta que el maratón termine o se repare manualmente.
