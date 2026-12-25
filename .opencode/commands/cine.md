---
description: Pipeline cinematográfico completo de la video-novel (guion -> biblia -> prompts -> generacion local)
agent: coordinator
---

Flujo /cine (arnes Base adaptado al proyecto ImagenVideo):

1. LEER memoria persistente: `bibles/` (personajes y firma visual) y `guiones/` (estado del guion y escenas pendientes).
2. El `guionista` redacta o actualiza la escena en `guiones/` (una escena = un clip LTX-2 de ~10s).
3. El `director` traduce la escena a prompts cinematográficos en inglés: FLUX para la imagen de referencia, LTX-2 (`video_api.json`) para el clip i2v. La firma visual de `bibles/` va SIEMPRE completa en cada prompt.
4. Generación SIEMPRE en local vía `py .opencode/skills/comfy-artista/generar_comfy.py` (PROHIBIDO tools.generate_image/tools.generate_video o cualquier modelo en la nube).
5. El `reviewer` verifica el clip (movimiento real con métrica ffmpeg scene-change, continuidad con la biblia) y reporta en español.
6. PEDIR PERMISO antes de lanzar cualquier maratón, lote o relanzamiento de job.
