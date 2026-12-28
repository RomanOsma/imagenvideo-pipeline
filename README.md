# 🎬 ImagenVideo — estudio de producción imagen y vídeo con IA

Pipeline de producción de una «video-novela» en local: **ComfyUI** genera las imágenes y los vídeos con los modelos que corren en tu PC (AMD RX 7800 XT, 16 GB de VRAM), y este repo guarda la bible del proyecto, los guiones, los flujos de generación y los scripts que los producen en lotes con control de calidad.

> Todo corre en local, sin servicios cloud: los resultados pesados y los logs no se versionan.

## Qué hay dentro

| Carpeta | Qué es |
|---|---|
| `bibles/` | La bible del proyecto: escenarios, estilo y personajes (garantiza la continuidad visual de las generacions) |
| `guiones/` | Guiones de los episodios y clips (markdown) |
| `flujos/` | Flujos JSON de ComfyUI (API): FLUX, SDXL, img2img, IPAdapter y vídeo |
| `scripts/` | Herramientas operativas: lotes (`.ps1`/`.bat`), control de calidad (`qc_*.py`) y maratón nocturno |
| `produccion/` | Estado de la producción, investigaciones y veredictos de cada fase |
| `web/` | `portada_capacidades.html`: página con las capacidades del estudio |
| `referencias/` | Imágenes de referencia de los lugares reales del proyecto |
| `assets/` | Resultados de generación (ignorado por git: son pesado y de prueba) |
| `.opencode/skills/` | Skill `comfy-artista`: el generador `generar_comfy.py` y su documentación |

## Cómo se produce

1. **Los motores**: Strata (servidor local de modelos de lenguaje, puerto 8080) y ComfyUI (puerto 8188). Regla de oro de VRAM: los 16 GB se comparten de forma exclusiva, nunca cargados a la vez modelos de texto y de imagen/vídeo grandes.
2. **Las tareas**: cada imagen o vídeo se lanza con los scripts de `scripts/` (lotes de imágenes, frames, anclajes con IPAdapter…) según el flujo de `flujos/` que corresponda.
3. **Los lotes largos y los vídeos** (25–40 min cada uno con LTX-2) se lanzan con el **maratón nocturno** (`scripts/maraton.bat`): una ventana propia de Windows, con log con timestamps en `logs/`, pre-check de ComfyUI y recuperación de Strata al final.
4. **El control de calidad**: `qc_fichas.py`, `qc_lugares.py` y `qc_anclaje_*.py` revisan los resultados y el veredicto se documenta en `produccion/`.

## Reglas del proyecto (importantes si lo lees con IA)

`AGENTS.md` y `opencode.json` definen cómo se trabaja aquí:

- Los **prompts de generación van en inglés** (mejor calidad del modelo); su traducción se reporta en la conversación y los documentos internos van en español.
- La bible (`bibles/`) es la fuente de la continuidad de personajes y estilo: cada generación la consulta.
- El historial de producción vive en `produccion/estado_*.md` y los veredictos de fase en `produccion/puerta_*.md`.
- Los commits van solo a mi nombre, cortos y sin trailers de atribución.

## Requisitos previos

- Windows con **ComfyUI Desktop** abierto y respondiendo en el puerto 8188.
- **Strata** en el puerto 8080 para las tareas que usan modelos de lenguaje.
- Los scripts de `scripts/` se lanzan con el CWD en la raíz del proyecto (los `.py` usan `RAIZ = os.getcwd()`).
