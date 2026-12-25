---
description: Genera las fichas de localización (location sheets) del mundo de la video-novel
agent: coordinator
---

Petición del usuario: $ARGUMENTS
(Si viene vacía: las 4 localizaciones de `bibles/escenarios.md`: calle, mercado, pasaje, meta y grada)

1. LEER las firmas de `bibles/escenarios.md` y la gramática de `bibles/estilo.md`.
2. El `escenografo` diseña el prompt de ficha EN inglés por localización: estilo v4 + `location reference sheet, wide establishing view` + firma de la LOC + luz fija del mundo (golden hour). Salida: `assets/fichas/loc_XX_nombre.png`.
3. MOSTRAR los prompts al usuario y PEDIR PERMISO para el lote.
4. Con permiso: lote.ps1 temporal con `--no-rearrancar-strata` en todas excepto la última; borrarlo al terminar.
5. El `verificador` compara cada ficha con su firma de la biblia (mundo coherente, luz consistente).
6. PUERTA DE USUARIO: aprobar las fichas de localización. Actualizar `bibles/escenarios.md` y `produccion/estado_XXX.md`.