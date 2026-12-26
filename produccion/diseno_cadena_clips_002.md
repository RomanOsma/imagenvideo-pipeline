# DISEÑO DE LA CADENA DE CLIPS — GUION 002 «La Carrera de la Ciudad Monumental» (Fase 4)

Estado: **DISEÑO COMPLETO, PENDIENTE DE PERMISO DEL DIRECTOR** (26-dic). No se ha lanzado nada.
Fuente de verdad: `guiones/guion_002_la_carrera_ciudad_monumental.md` (aprobado, puerta guion 25-dic).

## 1. Objetivo

Animar los 6 frames de escena aprobados (Fase 3, veredicto del director «aprobado como prueba»)
en 6 clips LTX-2.3 de ~10 s cada uno, **encadenados por último frame** según la tabla de
transiciones del guion. Duración total del episodio: ~60 s.

## 2. Cadena de producción (último frame → entrada del siguiente)

| # | Escena | Entrada del clip | Salida del clip | Frame extraído después |
|---|--------|------------------|-----------------|------------------------|
| 1 | E1 línea de salida | `assets/frames/escena_01_plaza_mayor.png` (FLUX aprobado) | `assets/clips/clip_01_e1_salida.mp4` | `entrada_e2.png` |
| 2 | E2 arrogancia y cálculo | último frame del clip 1 | `clip_02_e2_calculo.mp4` | `entrada_e3.png` |
| 3 | E3 arranque | último frame del clip 2 | `clip_03_e3_arranque.mp4` | `entrada_e4.png` |
| 4 | E4 atajo | último frame del clip 3 | `clip_04_e4_atajo.mp4` | `entrada_e5.png` |
| 5 | E5 clímax | último frame del clip 4 | `clip_05_e5_climax.mp4` | `entrada_e6.png` |
| 6 | E6 victoria y hook | último frame del clip 5 | `clip_06_e6_victoria.mp4` | `portada_candidata.png` |

El encadenado es la **mitigación principal de la deriva de personaje** que detectó el director
en los 6 frames FLUX: el clip 2 arranca con la cara que ya tiene el clip 1, y así hasta el 6.
Toda la cadena hereda una única identidad (la del frame escena_01), en vez de 6 identidades distintas.

## 3. Prompts de movimiento (anti-deriva)

- Los 6 prompts se leen **VERBATIM** del guion en tiempo de ejecución (regex
  `^- Prompt (EN):` del bloque de cada escena), igual que hizo el lote 002c para los frames.
  La fuente es el guion, nunca una copia manual.
- Cada prompt ya reescribe la **firma completa de cada personaje presente** (regla anti-deriva
  item 8 de la biblia de personajes) y lleva las cuatro refuerzos de anatomía humana
  (`natural human body proportions`, etc.) y la firma de localización LOC-C1 de Cáceres.
- El **enhancer de prompt** del flujo (`TextGenerateLTX2Prompt`, nodo 320:325) está **APAGADO**
  en `video_api.json` (nodo 320:328 `value: false`): el prompt crudo entra directo al
  condicionamiento, sin reescritura que couldría derivar la identidad. Verificado en el flujo.
- No se añade el sufijo de anatomía del lote 002b: ese sufijo corregía la anatomía de FLUX
  texto; en vídeo el ancla ya es el frame aprobado con anatomía correcta (veredicto del director).

## 4. Mecanismo de encadenado (nuevo tooling, ya verificado)

- `scripts/extraer_ultimo_frame.py`: extrae el último frame de un `.mp4` y lo guarda como PNG.
  Usa `imageio` + `imageio-ffmpeg` (instalados el 26-dic). El binario ffmpeg empaquetado
  **decodifica AV1** (el codec de salida de `video_api.json`): verificado el 26-dic con un
  video de prueba de 2 s (50 frames leidos, último frame guardado 640x360 RGB, OK).
- `scripts/lote_clips_002_ltx2.ps1` (ASCII puro, PARSE OK):
  1. Extrae los 6 prompts del guion (aborta si no hay exactamente 6).
  2. Valida el frame de entrada del clip 1 y el flujo `video_api.json`.
  3. Pre-check de ComfyUI (puerto 8188) antes de tocar la VRAM y antes de cada clip.
  4. Para cada clip: `generar_comfy.py --modo video --prompt <verbatim> --imagen <entrada> --salida <clip>`,
     con `--no-rearrancar-strata` en los 5 primeros (Strata se detiene ~4 min por tarea y se
     rearranca solo al final del lote).
  5. Tras cada clip OK: extracción del último frame → entrada del clip siguiente (o portada del 6).
  6. Si un clip falla o la extracción falla: **la cadena se aborta** (el siguiente clip necesita
     ese frame), se pasa al resumen y se repara Strata. Los clips ya generados se quedan.
  7. Al final: resumen con tiempos y tamaños, verificación de Strata (puerto 8080) y portada.

## 5. Coste y ventana de ejecución

- LTX-2.3 i2v: **~25-40 min por clip** (RX 7800 XT, 16 GB VRAM).
- Lote completo: **~2,5 a 4 horas**. Durante todo el tiempo **Strata queda detenido** (regla de
  oro de VRAM): el agente no puede responder ni atender al usuario hasta que el lote termine.
- Lanzamiento (pendiente de permiso del director), ventana desatada con retardo obligatorio:
  `Start-Process cmd.exe -ArgumentList '/c', 'timeout /t 30 /nobreak & powershell -ExecutionPolicy Bypass -File scripts\lote_clips_002_ltx2.ps1'`
- Log: `logs/lote_clips_002_ltx2_<fecha>.log`.

## 6. Riesgos y mitigaciones

| Riesgo | Mitigación |
|--------|------------|
| Deriva de personaje entre escenas (caveat del director en Fase 3) | Encadenado por último frame + firma completa reescrita en cada prompt |
| Clip falla a mitad (timeout externo, caída de ComfyUI) | Cadena se aborta limpiamente; Strata se repara al final; vídeos huérfanos recuperables de `ComfyUI-Shared\output\video\` |
| RAM agotada al staged el text encoder gemma-3 (crash de las 14:14) | Puerta de RAM de `generar_comfy.py` (≥16 GB libres y Strata muerto antes de enviar) |
| Extracción del último frame falla | Cadena se aborta con mensaje claro; se reanula manualmente desde el frame existente |
| Movimiento insuficiente en un clip | Veredicto humano del director; re-render de ese clip con prompt reforzado (la cadena permite reanudar) |

## 7. Plan de QC y montaje (fases siguientes)

1. Tras el lote: el **director** revisa cada clip contra su ficha (override humano en la puerta;
   Strata no tiene visión y los subagentes de verificación quedaron abandonados).
2. Clips aprobados → fase de montaje (cortar/ensamblar los 6 clips en `montages/`, voces Piper TTS
   en la fase de montaje según el guion, hook de Boreal «esta noche, bajo las estrellas»).
3. `portada_candidata.png` (último frame del clip 6) queda como imagen de portada del episodio.

## 8. Pendientes de decisión del director

- ¿Lanzo la cadena completa (2,5-4 h, Strata detenido) o solo el clip 1 como prueba (~40 min)
  antes de comprometer el maratón?
- ¿El clip 1 entra con el frame FLUX aprobado `escena_01_plaza_mayor.png` (diseño actual) o
  preferimos reforzar primero la identidad de los 6 frames?