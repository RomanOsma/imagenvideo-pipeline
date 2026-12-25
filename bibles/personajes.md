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
## FORMATO DE PERSONAJES: ANTROPOMOS (decisión del usuario, 25-dic)
Todos los personajes tienen FORMA HUMANOIDE (como la animación de frutas del duelo, pero con perros): cuerpo erguido como humano, PERO cara y pelaje reales y reconocibles de su raza (muzzle, orejas, ojos y constitución fieles a la raza). El estilo es FOTORREALISTA, no caricatura.

## Reglas de continuidad (para el director)
1. Cada prompt de personaje lleva: `anthropomorphic humanoid dog character` + FIRMA VISUAL completa (rasgos de la raza) + estilo global.
2. Estilo global del piloto (v2 antropomo): `photorealistic, cinematic, golden hour lighting, documentary style, standing on a cobblestone neighborhood street, shallow depth of field, humanoid upright posture, realistic fur texture, breed-accurate canine face`.
3. Las firmas de arriba describen los rasgos de la raza (pelaje, ojos, constitución); en el prompt humanoide se combinan con el prefijo antropomo y el estilo global.
4. Encadenado: el último frame de cada clip es la imagen de entrada del siguiente (regla de marathon_nocturno.ps1).
5. Voces (fase montaje): narración con Piper TTS local; aunque suene imperfecta al principio, se iterará.
