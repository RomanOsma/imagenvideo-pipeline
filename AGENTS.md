# CONTEXTO DE ARQUITECTURA LOCAL — PROYECTO IMAGENVIDEO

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
3. **ComfyUI Desktop (`http://127.0.0.1:8188`):**
   - Motor de renderizado local con flujos API guardados en `D:\proyectos\ImagenVideo\flujos\`:
     - `flux_api.json`: FLUX.1 Schnell (generación de imágenes de máxima calidad fotorrealista y texto legible, ~20-25s por imagen).
     - `sdxl_api.json`: SDXL (ilustración rápida, cómic y borradores, ~8-12s por imagen).
     - `video_api.json`: LTX-2.3 Image-to-Video (animación de imágenes a clips de vídeo de ~9s, ~25-30 min por clip).

## 3. Orquestador Automático de VRAM (`generar_comfy.py`)
Ubicado en `.opencode/skills/comfy-artista/generar_comfy.py`. Gestiona automáticamente todo el ciclo sin intervención manual:
1. **Liberación previa:** Descarga LM Studio (`lms unload --all`) y detiene Strata (`strata launch --stop`) para dejar los 16 GB de VRAM limpios.
2. **Inyección y envío:** Lee el flujo JSON correspondiente de `flujos/`, inyecta el prompt en inglés (soportando nodos `CLIPTextEncode`, `TextEncode` y `PrimitiveString`), genera semilla aleatoria y lo envía a la API de ComfyUI.
3. **Recuperación:** Espera el renderizado, copia el resultado desde `ComfyUI-Shared\output` a la ruta indicada en `D:\proyectos\ImagenVideo\assets\`.
4. **Restauración:** Vacía la caché de ComfyUI (`/free`), rearranca Strata en 64K en segundo plano (`CREATE_NO_WINDOW`), espera a que el puerto `8080` esté activo y programa una limpieza retardada de LM Studio a los 10 segundos.

## 4. Comandos y Reglas Operativas en OpenCode
- **PROHIBIDO** usar herramientas en la nube como `tools.generate_image` o `tools.generate_video`. Todo se ejecuta en local mediante la herramienta `shell` llamando a `py .opencode/skills/comfy-artista/generar_comfy.py`.
- **Atajo directo:** El comando `/comfy-artista` (definido en `.opencode/commands/comfy-artista.md`) enruta directamente al agente `Artista` y traduce la petición al inglés antes de lanzar el script.
- **Lotes múltiples (`.ps1`):** Cuando se piden varias imágenes o vídeos seguidos en un script PowerShell, se debe pasar el flag `--no-rearrancar-strata` en todas las llamadas excepto en la última, para no reiniciar Strata entre medias.
- **Modo Vídeo:** Nunca mezclar `--flujo sdxl_api.json` cuando se usa `--modo video` (en modo vídeo debe usar siempre `video_api.json` por defecto).
