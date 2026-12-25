# BIBLIA DE PERSONAJES — La Carrera del Barrio

Memoria persistente del proyecto (patrón Base/memory). La FIRMA VISUAL (en inglés) se reutiliza en TODOS los prompts para continuidad en LTX-2. Cada personaje se construye desde las características naturales de su raza.

## Rajar — Border Collie (protagonista, underdog)
- Rasgo de raza: inteligencia, observación, ética de trabajo → gana con la cabeza, no con la fuerza.
- Rol: el pequeño que nadie espera que gane; arco: del fondo de la fila → vencedor con ingenio.
- FIRMA VISUAL (EN): `a lean scruffy black-and-white border collie with sharp intelligent eyes and an alert determined posture`
- Voz emotional: tranquilo, calculador, sin arrogantia.

## Granate — English Mastiff (rival, campeón)
- Rasgo de raza: fuerza bruta, presencia imponente, terquedad → el favorito del público, pero lento y prepotente.
- Rol: antagonista físico; arco: campeón arrogante → humillado por la inteligencia del underdog.
- FIRMA VISUAL (EN): `a massive dark english mastiff with a broad chest, heavy jowls and a scarred eyebrow, arrogant imposing stance`
- Voz emotional: gruñón, presuroso, desprecia al pequeño.

## Flecha — Galgo (Spanish Greyhound) (estrella de velocidad)
- Rasgo de raza: velocidad pura, elegancia, muscle largo → el "reloj" de la carrera, sale disparado.
- Rol: corredor estrella que manda la primera vuelta pero se agota en la recta final.
- FIRMA VISUAL (EN): `a slender fawn greyhound with elegant long legs and tense lean muscle, sleek athletic build`
- Voz emotional: competitivo, elegante, algo frío.

## Boreal — Husky Siberiano (wildcard)
- Rasgo de raza: resistencia (endurance), belleza, capricho → aguanta todo pero hace su propia jugada.
- Rol: el que frena a los demás y sorprende; arco: neutrally impredecible → reta a Rajar a revancha (hook de secuela).
- FIRMA VISUAL (EN): `a blue-eyed siberian husky with white and grey fur and a thick mane, mischievous playful grin`
- Voz emotional: travieso, impredecible, carismático.

## Manchas — Beagle (explorador / informador)
- Rasgo de raza: olfato prodigioso, curiosidad de pandilla → el que huele el atajo y alerta a la multitud.
- Rol: apoyo informativo; aparece en la escena del atajo y del final.
- FIRMA VISUAL (EN): `a tricolor beagle with floppy ears and a curious nose, sniffing the ground eagerly`
- Voz emotional: curioso, nerviosamente entusiasta.

## Chispas — Jack Russell Terrier (sidekick cómico)
- Rasgo de raza: energía desbordada, tenacidad, valentía desproporcionada → el alma fiestera del barrio.
- Rol: sidekick cómico; anima a la multitud y comenta la carrera.
- FIRMA VISUAL (EN): `a small wiry white jack russell terrier with brown patches and an energetic lively posture`
- Voz emotional: rápido, saltarín, valiente y ruidoso.

---
## FORMATO DE PERSONAJES: CUERPO HUMANO + CABESA DE PERRO (v3, decisión del usuario 25-dic)
Cada personaje es un CUERPO HUMANO erguido con la CABESA DE SU PERRO: la cabeza es fiel a la raza (muzzle, orejas, ojos y pelaje) y el cuerpo humano tiene la constitución de la raza (mastín = enorme y de pecho ancho). Estilo v4 (25-dic): versión 3D cartoon Pixar (cuerpos estilizados y amigables, colores vivos, iluminación cálida); el fotorrealista se descartó por fallos de anatomía AI visibles. No es "furry" peludo-antropomorfo.

## PROTOCOLO DE FICHAS (workflow Pixar, 25-dic, inspirado en "HOW TO MAKE A PIXAR STYLE ANIMATED FILM WITH AI" de Daisy Studios)
La FICHA ES el personaje: cada personaje se diseña ANTES de las escenas con una hoja modelo multi-vista (turnaround: frontal, lateral, tres cuartos y posterior) en estilo v4 cartoon, guardada en `assets/fichas/ficha_XX_nombre.png`. Las localizaciones tienen su ficha (`assets/fichas/loc_XX.png`, ver bibles/escenarios.md). Las escenas se anclan a la firma de su ficha y el `verificador` compara cada asset contra su ficha antes de aprobarlo (anti-deriva de identidad). Las fichas se generan en lote (lote.ps1 con `--no-rearrancar-strata` en todas salvo la última) y SIEMPRE con permiso del usuario.

## Reglas de continuidad (para el director)
1. Cada prompt de personaje lleva el prefijo v3: `photorealistic character portrait, a human body with the head of a dog, upright human posture, the dog head realistic and breed-accurate` + FIRMA (cabeza y cuerpo de la raza) + estilo global.
2. Estilo global del piloto (v3): `documentary style, golden hour lighting, cinematic, standing on a cobblestone neighborhood street, shallow depth of field, photorealistic`.
3. Encadenado: el último frame de cada clip es la imagen de entrada del siguiente (regla de marathon_nocturno.ps1).
4. Voces (fase montaje): narración con Piper TTS local; aunque suene imperfecta al principio, se iterará.

## Estado del piloto (25-dic): v3 APROBADO con reservas
Usuario confirma: raza reconocible, formato cuerpo humano + cabeza de perro funciona. Mejoras pendientes:
1. Algunos personajes sin pelaje animal en las partes del cuerpo humano (brazos/piernas/torso) -> los prompts de escena añaden `fur-covered human limbs`.
2. Cuerpos desnudos muestran fallos -> evaluar ropa por personaje (personalidad) en la próxima iteración.
3. Antes del maratón completo: prueba de UN clip (E5, clímax) para validar fórmula v3 animada + métrica de movimiento (scene changes > 0.03).
4. LECCION (prueba E5, 25-dic): el prompt de escena heredo el vocabulario del guion ("dog race", "pack of dogs") y FLUX drew real dogs (FORMA ANIMAL en vez de cuerpo humano + cabeza de perro). REGLA: todo prompt de escena lleva el prefijo v3 SIEMPRE al principio y describe "human bodies wearing dog heads" como sujeto; nunca "dogs" como sujeto de la accion.
5. El encadenado frame-clip funciona (prueba_video_01.mp4 renderizo OK en ~25 min); el fallo fue SOLO la frame inicial. Pipeline validado, prompt de escena corrigiendo.
6. PROPORCIONES (pedido del usuario tras la prueba E5): los cuerpos humanos deben verse mas proporcionados y claramente humanos: reforzar en los prompts de escena "natural human body proportions", "every body below the neck is 100 percent human anatomy", "canine head sitting naturally on human shoulders".
7. ESTILO v4 ADOPTADO (decision del usuario, 25-dic): el cartoon 3D gana la comparacion A/B contra el fotorrealista (este muestra fallos de anatomia AI visibles). El piloto se renderiza en estilo 3D cartoon animation. Nueva linea de estilo global para TODOS los prompts de escena: `3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, stylized friendly character bodies, breed-accurate canine heads, warm lighting`. La formula v3 (cuerpo humano + cabeza de perro) y la regla de proporciones se conservan en version cartoon. Clip de prueba animado renderizado y APROBADO por el usuario con una reserva (ver item 8). Antes del marathon completo se generan las FICHAS de personaje y localizacion como ancla de identidad (PROTOCOLO DE FICHAS).
8. LECCION (clip prueba cartoon, 25-dic): prueba_video_02_cartoon.mp4 APROBADO ("muy bien") pero con un fallo: un personaje se transforma en el perro enorme a mitad de escena (deriva de identidad de LTX-2). Mitigacion: (a) fichas de personaje como ancla visual, (b) el prompt de movimiento reescribe la firma COMPLETA de cada personaje presente en la escena, (c) si persiste, acortar el shot o regenerar con el verificador marcando la deriva.
