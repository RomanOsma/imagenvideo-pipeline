# BIBLIA DE ESTILO — La Carrera del Barrio (v4, 3D cartoon)

Estilo global adoptado por el usuario el 25-dic (comparación A/B cartoon vs fotorrealista: el cartoon gana). Este archivo es la GRAMÁTICA de todo prompt visual del proyecto (frames FLUX y clips LTX-2).

## Línea de estilo global (SIEMPRE al principio de todo prompt)
`3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, stylized friendly character bodies, breed-accurate canine heads, warm lighting`

## Gramática del prompt (orden estricto)
1. Línea de estilo global (v4).
2. Shot y cámara: `cinematic close-up`, `dynamic tracking shot`, `camera slowly panning`, `slow orbit`, + `motion blur` en acción.
3. Sujeto humano con cabeza de perro: `a cartoon human [runner/character] with the head of a [raza + firma de bibles/personajes.md]`. NUNCA "dogs" ni "pack of dogs" como sujeto (biblia de personajes, item 4).
4. Acción y puesta en escena de la escena del guion.
5. Firma de la localización (bibles/escenarios.md, LOC1-LOC4).
6. Refuerzo de proporciones (biblia de personajes, item 6): `natural human body proportions`, `fur-covered human limbs`, `canine heads sitting naturally on human shoulders`, `every body below the neck is 100 percent human anatomy`.
7. Luz: `warm golden hour light` (luz fija del mundo).

## Reglas de movimiento para LTX-2 (vídeo)
- Movimiento cartoon exagerado: `exaggerated cartoon motion`, poses gozosas exageradas en multitudes (`joyful exaggerated poses`).
- ANCLA DE IDENTIDAD: reescribir la firma COMPLETA de cada personaje presente en la escena (anti-deriva a forma animal a mitad de clip, biblia de personajes item 8).
- El enhancer del prompt (nodo 320:328 de video_api.json) queda APAGADO: el wording cinematográfico se escribe a mano (receta validada).

## Qué no cambia
- Formato personaje v3: cuerpo humano + cabeza de perro (bibles/personajes.md).
- Generación SOLO local (ComfyUI vía generar_comfy.py); nube prohibida.
- Modo vídeo: siempre video_api.json; nunca sdxl_api.json en vídeo.