# ESTADO DE PRODUCCIÓN — Episodio 001 "La Carrera del Barrio"

Tracker SDD: una fila por escena, actualizada por el coordinator tras cada fase. Las fases terminan con PUERTA DE USUARIO (veredicto a ojos); los lotes y maratones SIEMPRE con permiso previo.

## Fases globales
| Fase | Estado |
|---|---|
| 0. Memoria (bibles + guion + tracker) | OK — estilo v4 cartoon + guion v2 (commit 02f0c04) |
| 0b. Sistema base /cine v2 (SDD-cine) | OK — skill cine-sdd, bibles de escenarios/estilo, tracker, comandos nuevos y agentes escenografo/verificador/montador + prompts v2 (commit d3d476d) |
| 1. Guion guion_001 v2 | OK — 6 escenas reescritas en cartoon |
| 2. Fichas (6 personajes + 4 localizaciones) | PENDIENTE — lote con permiso del usuario |
| 3. Frames (6 escenas FLUX ancladas a fichas) | PENDIENTE — puerta de usuario |
| 4. Clips (6 LTX-2 encadenados por último frame) | PENDIENTE — puerta de usuario |
| 5. QC (revisor métricas + verificador visión) | PENDIENTE — bucle de corrección |
| 6. Montaje (montador: cadena + transiciones + voces Piper) | PENDIENTE |

## Registro de cadena de escenas (último frame -> entrada del siguiente)
| Escena | Frame | Clip | QC | Último frame (entrada cadena) |
|---|---|---|---|---|
| E1 línea de salida | — | — | — | — |
| E2 arrogancia y estudio | — | — | — | — |
| E3 el arranque | — | — | — | — |
| E4 el atajo | — | — | — | — |
| E5 clímax | assets/escena_05_climax_cartoon.png (APROBADA) | assets/prueba_video_02_cartoon.mp4 (APROBADO con fallo: deriva a mitad de escena, item 8 de la biblia) | 6 scene changes >0.03, 9.96 s, 1280x704 | — |
| E6 resolución y hook | — | — | — | — |

## Fallos conocidos (bucle de corrección)
1. prueba_video_02_cartoon.mp4: un personaje se transforma en el perro enorme a mitad de escena (deriva de identidad LTX-2). Mitigación pendiente de aplicar: fichas de personaje como ancla + firma completa reescrita en el prompt de movimiento (ver item 8 de bibles/personajes.md).