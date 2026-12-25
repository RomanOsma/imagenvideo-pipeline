---
name: cine-sdd
description: Manual del pipeline cinematográfico de la video-novel (SDD adaptado a cine, workflow Pixar): fases, roles de agentes, fichas de personaje y localización, bibles de memoria, puertas de usuario y permisos. Cargar SIEMPRE al ejecutar /cine u orquestar producción.
metadata:
  opencode/slash: "true"
---

# Skill: SDD-cine — Sistema de producción cinematográfica local

Manual del pipeline local de "La Carrera del Barrio". Adapta el patrón SDD (specs como memoria persistente) al cine y al workflow Pixar-style (la FICHA ES el personaje: hoja modelo multi-vista que ancla la identidad).

## Mapa de carpetas (memoria persistente)
- `bibles/personajes.md` — personajes: firma visual, formato v3, protocolo de fichas, lecciones (numera item por item).
- `bibles/escenarios.md` — localizaciones: firma de cada LOC + ficha imagen.
- `bibles/estilo.md` — gramática de TODO prompt (estilo v4 cartoon, orden estricto, anti-deriva).
- `guiones/` — guiones: una escena = un clip de ~10s con transición (último frame -> siguiente).
- `produccion/estado_XXX.md` — tracker por episodio: fases + registro de cadena de escenas.
- `produccion/qc_XXX.md` — informes de control de calidad por episodio.
- `assets/` — frames y clips. `assets/fichas/` — fichas de personajes (ficha_XX_nombre.png) y localizaciones (loc_XX.png).
- `montajes/` — ensamblaje final por episodio.
- `flujos/` — flujos API de ComfyUI (flux_api.json, sdxl_api.json, video_api.json).

## El equipo (agentes de opencode.json)
| Agente | Rol |
|---|---|
| coordinator | Orquesta fases y puertas (tú) |
| guionista | Guiones en guiones/ |
| escenografo | Localizaciones: bibles/escenarios.md + fichas loc_XX |
| director | Shots y prompts en inglés (gramática de bibles/estilo.md) |
| artista | Genera en ComfyUI local (VRAM gestionada por generar_comfy.py) |
| verificador | QC visión contra fichas (LM Studio VL): identidad, anatomía, deriva |
| revisor | QC mecánico: métricas ffmpeg + cadena de continuidad |
| montador | Une clips: cadena, transiciones, voces Piper TTS |
| planner / implementer | Planificación de episodios y scripts/automatizaciones |

## Fases y puertas (cada fase termina con veredicto del usuario)
1. LEER toda la memoria: bibles/ (los 3 archivos), guiones/, produccion/estado_XXX.md.
2. GUION (guionista) -> puerta de usuario.
3. FICHAS: personajes (turnaround multi-vista) + localizaciones -> el escenografo/director diseñan los prompts, el artista genera en lote (lote.ps1 con --no-rearrancar-strata en todas excepto la última) CON PERMISO -> verificador verifica cada ficha contra la biblia -> puerta de usuario.
4. FRAMES: una escena FLUX por la gramática de bibles/estilo.md, anclada a la firma de su ficha -> puerta de usuario.
5. CLIPS: LTX-2 i2v encadenado por último frame (timeout 1800000; lotes largos = maraton_nocturno.ps1 en ventana independiente, SIEMPRE con permiso) -> revisor métricas + verificador visión -> puerta de usuario.
6. QC / bucle de corrección: veredicto DERIVA o FALLO ANATOMÍA -> el director corrige el prompt y se regenera el asset afectado.
7. MONTAJE (montador): verificar cadena, ffmpeg concat con re-encode uniforme, transiciones suaves, voces Piper TTS local -> vídeo final en montajes/.

## Reglas inviolables
- SOLO local: PROHIBIDO tools.generate_image / tools.generate_video y cualquier modelo en la nube.
- Permiso SIEMPRE antes de lotes, maratones o relanzamientos de job (una petición directa del usuario cuenta como permiso para ese job).
- Regla de oro VRAM: nunca LLM grande + ComfyUI multimedia a la vez (generar_comfy.py gestiona el relevo y la puerta de RAM).
- Modo vídeo: video_api.json por defecto; nunca mezclar sdxl_api.json en modo vídeo.
- Sujeto personaje: SIEMPRE "cuerpo humano con cabeza de perro" (fórmula v3); nunca "dogs" como sujeto.
- El enhancer 320:328 de video_api.json queda APAGADO; wording a mano.