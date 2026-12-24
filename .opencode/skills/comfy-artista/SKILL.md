---
name: comfy-artista
description: Genera imagenes (FLUX o SDXL) o videos en local usando ComfyUI gestionando automaticamente la VRAM de Strata y LM Studio en la RX 7800 XT (16 GB).
metadata:
  opencode/slash: "true"
---

# Skill: Generacion Multimedia Local con Relevo Automatico de VRAM

Usa esta skill siempre que el usuario pida generar una **imagen** o un **video** en local, o cuando un proyecto necesite un recurso visual generado desde cero.

## Flujos disponibles en la carpeta `flujos/`
- `flux_api.json` (Por defecto para `--modo imagen`): Maxima calidad fotorrealista y texto legible (FLUX.1 Schnell).
- `sdxl_api.json` (Alternativa rapida para `--modo imagen`): Mas ligero y veloz (SDXL Base + Refiner).
- `video_api.json` (Por defecto para `--modo video`): Animacion de imagen a video (LTX-2.3).

## Instrucciones para el Agente
1. Traduce siempre la peticion del usuario a un **prompt descriptivo y detallado en ingles**.
2. Ejecuta el script mediante la herramienta de terminal (`bash`) usando siempre `py`:

### Generar imagen con FLUX (por defecto, maxima calidad):
```bash
py .opencode/skills/comfy-artista/generar_comfy.py --modo imagen --prompt "tu prompt detallado en ingles" --salida "assets/imagen_flux.png"
```

### Generar imagen con SDXL (alternativa rapida):
```bash
py .opencode/skills/comfy-artista/generar_comfy.py --modo imagen --flujo sdxl_api.json --prompt "tu prompt detallado en ingles" --salida "assets/imagen_sdxl.png"
```

### Generar video a partir de una imagen previa:
```bash
py .opencode/skills/comfy-artista/generar_comfy.py --modo video --prompt "movimiento de camara y accion en ingles" --imagen "assets/imagen_flux.png" --salida "assets/video.mp4"
```

3. Si el usuario pide no volver a arrancar Strata al terminar, añade `--no-rearrancar-strata`.
