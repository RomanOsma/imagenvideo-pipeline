---
description: Genera o refresca las fichas de personaje (hoja modelo multi-vista) de la video-novel
agent: coordinator
---

Petición del usuario: $ARGUMENTS
(Si viene vacía: las 6 fichas de todos los personajes de `bibles/personajes.md`; si indica un personaje: solo esa ficha)

1. LEER las firmas visuales de `bibles/personajes.md` y la gramática de `bibles/estilo.md`.
2. Diseñar el prompt de ficha EN inglés por personaje: estilo v4 + `character model sheet, turnaround views: front, side, back, three-quarter` + fórmula cuerpo humano con cabeza de perro + firma de la raza + refuerzo de proporciones + pelaje en extremidades. Salida: `assets/fichas/ficha_XX_nombre.png`.
3. MOSTRAR los prompts al usuario y PEDIR PERMISO para el lote.
4. Con permiso: crear un único lote.ps1 temporal que llame a generar_comfy.py con `--no-rearrancar-strata` en todas excepto la última; borrarlo al terminar.
5. El `verificador` (visión) comprueba cada ficha contra la biblia: raza reconocible, cuerpo humano con proporciones naturales, pelaje en extremidades, sin deriva a forma animal.
6. PUERTA DE USUARIO: aprobar las fichas antes de usarlas en escenas. Actualizar `bibles/personajes.md` y `produccion/estado_XXX.md`.