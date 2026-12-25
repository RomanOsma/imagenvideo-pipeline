---
description: Pipeline cinematográfico completo de la video-novel (SDD-cine: memoria -> fichas -> frames -> clips -> QC -> montaje)
agent: coordinator
---

Carga la skill `cine-sdd` y ejecuta el pipeline del episodio con el usuario:

1. LEER toda la memoria persistente: `bibles/` (personajes, escenarios, estilo), `guiones/` y `produccion/estado_XXX.md`.
2. Fases en orden (cada una termina con una PUERTA DE USUARIO, veredicto a ojos): guion (guionista) -> fichas de personajes y localizaciones (diseño de escenografo/director, generación en lote del artista con permiso, verificación del verificador) -> frames (artista, FLUX anclado a fichas) -> clips (artista, LTX-2 encadenado por último frame, timeout 1800000) -> QC (revisor métricas + verificador visión, bucle de corrección) -> montaje (montador).
3. Generación SIEMPRE en local vía `py .opencode/skills/comfy-artista/generar_comfy.py` (PROHIBIDO tools.generate_image/tools.generate_video o cualquier modelo en la nube).
4. PEDIR PERMISO antes de cualquier lote, maratón o relanzamiento de job (una petición directa del usuario cuenta como permiso para ese job concreto).
5. ACTUALIZAR `produccion/estado_XXX.md` tras cada fase (tabla de fases + registro de cadena de escenas).