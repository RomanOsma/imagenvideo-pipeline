# ESTADO DE PRODUCCIÓN — "La Carrera de la Ciudad Monumental" (guion 002, Cáceres)

Tracker SDD: una fila por escena, actualizada por el coordinator tras cada fase. Las fases terminan con PUERTA DE USUARIO (veredicto a ojos); los lotes y maratones SIEMPRE con permiso previo.
Nota: guion_001 (La Carrera del Barrio) queda SUPERSEDIDO y nunca se produce; este tracker pasa a rastrear guion_002 (ciudad real: Cáceres, UNESCO).

## Fases globales
| Fase | Estado |
|---|---|
| 0. Memoria (bibles + guion + tracker) | OK — estilo v4 cartoon + guion 002 APROBADO (puerta guion, 25-dic) |
| 0b. Sistema base /cine v2 (SDD-cine) | OK — skill cine-sdd, bibles, tracker, agentes (commit d3d476d) + regla de idioma y fase investigación (commit 0412155) |
| 1. Guion guion_002 | OK — 6 escenas en el casco antiguo de Cáceres; LOC-C1 añadida a bibles/escenarios.md; 15 fotos de referencia en referencias/caceres/ |
| 2. Fichas (6 personajes + 1 localización LOC-C1) | PENDIENTE — lote de 7 imágenes FLUX con permiso del usuario |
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
