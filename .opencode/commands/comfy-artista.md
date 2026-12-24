---
description: Genera imagenes o videos en local usando ComfyUI sin censura
agent: artista
---
Peticion del usuario: $ARGUMENTS

Traduce al ingles la descripcion visual de la peticion anterior y ejecuta INMEDIATAMENTE en la herramienta `shell` el script local sustituyendo los campos entre corchetes `<...>`:

`py .opencode/skills/comfy-artista/generar_comfy.py --modo imagen --prompt "<descripcion_visual_detallada_en_ingles>" --salida "<ruta_assets_png>"`

Reglas:
- Si la peticion pide generar una imagen nueva con SDXL (y NO es un video), añade `--flujo sdxl_api.json`.
- Si la peticion pide animar una imagen en video, usa SIEMPRE `--modo video --prompt "<movimiento_en_ingles>" --imagen "<ruta_entrada_png>" --salida "<ruta_salida_mp4>"` (NUNCA añadas `--flujo sdxl_api.json` en modo video).
- PROHIBIDO usar `tools.generate_image` ni `tools.generate_video`.
