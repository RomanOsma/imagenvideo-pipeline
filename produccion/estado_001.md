# ESTADO DE PRODUCCIÓN — "La Carrera de la Ciudad Monumental" (guion 002, Cáceres)

Tracker SDD: una fila por escena, actualizada por el coordinator tras cada fase. Las fases terminan con PUERTA DE USUARIO (veredicto a ojos); los lotes y maratones SIEMPRE con permiso previo.
Nota: guion_001 (La Carrera del Barrio) queda SUPERSEDIDO y nunca se produce; este tracker pasa a rastrear guion_002 (ciudad real: Cáceres, UNESCO).

## Fases globales
| Fase | Estado |
|---|---|
| 0. Memoria (bibles + guion + tracker) | OK — estilo v4 cartoon + guion 002 APROBADO (puerta guion, 25-dic) |
| 0b. Sistema base /cine v2 (SDD-cine) | OK — skill cine-sdd, bibles, tracker, agentes (commit d3d476d) + regla de idioma y fase investigación (commit 0412155) |
| 1. Guion guion_002 | OK — 6 escenas en el casco antiguo de Cáceres; LOC-C1 añadida a bibles/escenarios.md; 15 fotos de referencia en referencias/caceres/ |
| 2. Fichas (6 personajes + 1 localización LOC-C1) | LOTE OK 7/7 (commit a805ff0) — QC (`qc_fichas.py`, informe `produccion/qc_fichas_002.md`): **6/7 APROBADO**; LOC-C1 = FALLO ESTILO. REGENERADA con FLUX (23:12) pero el re-QC (`qc_fichas_002_loc_c1_caceres_retest.md`, 23:16) vuelve a fallar: FLUX renderiza fotorrealista pese al prompt cartoon. VÍA NUEVA (decisión del usuario): validar 5 imágenes cartoon de nano banana online (`qc_lugares.py`, ventana desatada, 23-dic 23:28-23:35). RESULTADO (`produccion/qc_lugares_nanobanana.md`): **3/5 APROBADAS** — `image_15ad64e4` (callejón del casco antiguo), `image_8107c7b` (plaza con ayuntamiento), `image_e58b362a` (plaza con torre y arcos); 2 FALLO ESTILO (`image_1bb255ce`, `image_210fe4a7`, demasiado fotorrealistas). PENDIENTE: el usuario elige cuál sustituir la LOC-C1 → copiar a `assets/fichas/loc_c1_caceres.png` → re-QC de la ficha → cerrar puerta de usuario (7/7) |
| 3. Frames (6 escenas FLUX ancladas a fichas) | PENDIENTE — puerta de usuario |
| 4. Clips (6 LTX-2 encadenados por último frame) | PENDIENTE — maratón ~2,2-2,7 h, permiso obligatorio |
| 5. QC (revisor métricas + verificador visión) | PENDIENTE — bucle de corrección |
| 6. Montaje (montador: cadena + transiciones + voces Piper) | PENDIENTE |

## Registro de cadena de escenas (último frame -> entrada del siguiente)
| Escena | Frame | Clip | QC | Último frame (entrada cadena) |
|---|---|---|---|---|
| E1 línea de salida (Plaza Mayor + Torre de Bujaco) | — | — | — | — |
| E2 arrogancia y cálculo (allejo entre palacios) | — | — | — | — |
| E3 el arranque (calle empedrada) | — | — | — | — |
| E4 el atajo (allejo de los palacios) | — | — | — | — |
| E5 clímax (Arco de la Estrella, rebase) | — | — | — | — |
| E6 victoria y hook (revancha nocturna de Boreal) | — | — | — | — |

## Fallos y pendientes conocidos (bucle de corrección)
1. prueba_video_02_cartoon.mp4 (guion viejo): un personaje se transforma en el perro enorme a mitad de escena (deriva de identidad LTX-2). Mitigación ya incorporada en guion 002: firma COMPLETA de cada personaje presente en cada prompt + fichas como ancla (biblia de personajes item 8).
2. Fotos pendientes de investigación: `torre_las_ciguenas.jpg` y `casa_mudejar.jpg` (rate-limit 429 de Wikimedia en las dos rutas). No bloqueantes: los hitos del guion ya tienen referencia fotográfica.
3. El agente `investigador` formal está propuesto pero no construido; la fase 0 de investigación se ejecuta por el coordinator con websearch/webfetch.
4. RESUELTO (25-dic, decisión del usuario: solo referencia): las 8 capturas Street View crudas de la Plaza Mayor se limpiaron con `limpiar_lugares.py` y quedaron en `referencias/caceres/streetview/` (plaza_mayor_sv_01..08.png, 1024x576). Las crudas en `assets/lugares/` no están versionadas; se pueden borrar cuando se quiera.
5. LIMITACIÓN del verificador por subagente (25-dic 22:30, DEFINITIVA): el modelo de visión de LM Studio (qwen2.5-vl-7b) tiene contexto 8192 tokens y el subagente `verificador` arrastra ~7K tokens de contexto de pipeline solo con el sistema: cada petición desborda (9408-9438 tokens) incluso con 1 sola imagen. Además, lanzarlo con Strata cargado viola la regla de oro de VRAM (los dos modelos se pelean por los 16 GB y todo va lento — confirmado por el usuario 25-dic). LOS 3 SUBAGENTES DE QC ABANDONADOS. NUEVO MECANISMO (decisión del usuario: ciclo Strata off → LM Studio → Strata on): `qc_fichas.py` + `qc_fichas.bat` (ventana desatada, patrón maratón) detienen Strata, analizan las 7 fichas con llamadas directas y cortas a la API de LM Studio (1 imagen por llamada, ~2K tokens, holgado en 8192), escriben `produccion/qc_fichas_002.md` y rearrancan Strata en el `finally`. Mismo patrón para el QC de frames y clips en las fases 3-5 (adaptar la lista de items a verificar). `qc_fichas.py` acepta un filtro opcional (`py qc_fichas.py loc_c1_caceres.png` re-verifica solo esa ficha y escribe informe `_retest`).
6. LOC-C1 y FLUX (25-dic 23:16): la regeneración con prompt cartoon reforzado ("explicitly NOT photorealistic") vuelve a fallar el QC de estilo — FLUX.1 Schnell renderiza el casco antiguo de Cáceres con aspecto fotorrealista. DECISIÓN DEL USUARIO: pivotar a imágenes cartoon generadas online con nano banana (`assets/lugares/image_15ad64e4/1bb255ce/210fe4a7/8107c7b/e58b362a.jpeg`, 23:18-23:23); `qc_lugares.py` las valida con el modelo de visión (mismo ciclo regla de oro) y la que pase se propone como nueva LOC-C1. Los 8 `PlazaCaceres*.png` de assets/lugares (21:50) quedan pendientes de identificar (¿capturas reales de Google Earth para transformar a cartoon?).
