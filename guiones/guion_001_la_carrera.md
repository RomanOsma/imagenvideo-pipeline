# GUION 001 — La Carrera del Barrio (piloto)

Formato SDD (patrón Base/specs): una escena = un clip LTX-2 de ~10s, encadenado por último frame.
Estado: v2 CARTOON 3D (estilo adoptado por el usuario, 25-dic) — pendiente veredicto del clip de prueba y permiso de producción.
Duración total estimada: 6 clips ≈ 60 s. Estilo global: 3D animated cartoon (Pixar-style CGI), warm lighting.

## Linea de estilo global (v4 cartoon, va al principio de TODOS los prompts de escena)
`3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, stylized friendly character bodies, breed-accurate canine heads, warm lighting`

## Reglas de sujeto (biblia items 4 y 6, en version cartoon)
- El sujeto SIEMPRE es "human bodies wearing dog heads" / "cartoon human characters with the head of a [raza]". Nunca "dogs", "pack of dogs" ni "dog race" como sujeto de la accion.
- Refuerzo de proporciones en cada prompt: `natural human body proportions`, `fur-covered human limbs`, `canine heads sitting naturally on human shoulders`, `every body below the neck is 100 percent human anatomy`.
- Carreras y calles: "neighborhood street race", "cobblestone neighborhood street" (sin la palabra "dog race").

---

## E1 — La línea de salida
- Visual (ES): La multitud de personajes con cabezas de perro de todas las razas se alinea en la línea de salida de la carrera del barrio. Rajar, el pequeño border collie, al fondo; Granate, el mastín campeón, imponente en medio. La multitud se ríe del pequeño.
- Prompt (EN): `3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, warm lighting: a crowd of cartoon characters, human bodies wearing the heads of different dog breeds, lining up at a starting line on a cobblestone neighborhood street, in the back a slim cartoon human runner with the head of a lean scruffy black-and-white border collie with sharp intelligent eyes and an alert determined posture looking small and underestimated, in the middle a huge broad-chested cartoon character with the head of a dark english mastiff with heavy jowls and a scarred eyebrow towering arrogantly, the crowd laughing at the little one, camera slowly panning across the line, every character has natural human body proportions with fur-covered human limbs and canine heads sitting naturally on human shoulders`
- Transición: último frame (Rajar con mirada determinada) → E2.

## E2 — La arrogancia y el estudio
- Visual (ES): Granate se burla de Rajar. Rajar no se altera: observa la pista con ojos que calculan; ve un atajo entre los puestos del mercado.
- Prompt (EN): `3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, warm lighting: cinematic close-up shot, a huge broad-chested cartoon character with the head of a dark english mastiff with scarred eyebrow growling mockingly down at a slim cartoon human runner with the head of a lean scruffy black-and-white border collie with sharp intelligent eyes, the border collie calmly studying the street market ahead calculating a shortcut in his eyes, camera slowly pushing in on the collie's eyes, every character has natural human body proportions with fur-covered human limbs and canine heads sitting naturally on human shoulders`
- Transición: último frame (ojis del collie) → E3.

## E3 — El arranque
- Visual (ES): Sale la carrera: Flecha (galgo) dispara con una velocidad explosiva; Boreal (husky) lo sigue con resistencia constante; Granate arranca pesado en medio del grupo.
- Prompt (EN): `3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, warm lighting: dynamic cinematic tracking shot of a neighborhood street race beginning on a cobblestone street, a slender athletic cartoon human runner with the head of a fawn greyhound sprinting explosively in front with elegant long limbs, a cartoon human runner with the head of a blue-eyed siberian husky following with steady endurance, a huge dark english mastiff-headed cartoon character lumbering heavily in the middle of the group, camera tracking alongside the runners, exaggerated cartoon motion, motion blur, every character has natural human body proportions with fur-covered human limbs and canine heads sitting naturally on human shoulders`
- Transición: último frame (pelotón) → E4.

## E4 — El atajo
- Visual (ES): Rajar se cuela por el estrecho pasaje entre los puestos del mercado mientras los demás siguen por la ruta principal. Manchas (beagle), desde la grada, huele y descubre el paso.
- Prompt (EN): `3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, warm lighting: cinematic shot, a slim cartoon human runner with the head of a lean scruffy black-and-white border collie slipping through a narrow passage between market stalls while the other racers follow the main route, on the sideline a cartoon character with the head of a tricolor beagle with floppy ears sniffing the ground eagerly and noticing the shortcut, camera following the slim human runner through the tight alley, dust and warm golden light, every character has natural human body proportions with fur-covered human limbs and canine heads sitting naturally on human shoulders`
- Transición: último frame (collie saliendo del pasaje) → E5.

## E5 — El clímax: la remontada
- Visual (ES): Rajar emerge del atajo y en la recta final alcanza a Granate y lo adelanta; la multitud estalla.
- Prompt (EN): `3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, warm lighting: exciting cinematic climax shot, a slim cartoon human runner with the head of a lean scruffy black-and-white border collie bursting out of a narrow alley onto the final straight of the neighborhood race at full speed, fur-covered limbs straining with exaggerated cartoon motion, overtaking the huge broad-chested cartoon character with the head of a dark english mastiff with heavy jowls who swivels to react, the crowd of cartoon characters with canine heads cheering and waving with joyful exaggerated poses, colorful vibrant lighting with warm golden hour glow, camera fast tracking shot with motion blur, every character has natural human body proportions with canine heads sitting naturally on human shoulders`
- Transición: último frame (collie al frente) → E6.

## E6 — La resolución y el hook
- Visual (ES): Rajar cruza la línea de meta primero; la pandilla lo celebra alrededor. Boreal se acerca y lo reta a una revancha (gancho para la secuela).
- Prompt (EN): `3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, warm lighting: heartwarming cinematic shot, a slim cartoon human runner with the head of a lean scruffy black-and-white border collie crossing the finish line first while the crowd of cartoon characters with canine heads swarms around him celebrating with joyful exaggerated poses, a cartoon character with the head of a blue-eyed siberian husky with mischievous playful grin approaching and challenging him to a rematch, camera slowly orbiting the winner, golden hour light, every character has natural human body proportions with fur-covered human limbs and canine heads sitting naturally on human shoulders`
- Transición: fin del piloto (hook: revancha de Boreal → guion 002).

---
## Notas de producción
- Cada escena: frame FLUX en cartoon (linea de estilo v4 + firma del personaje en forma humano+cabeza) → clip LTX-2 i2v ~10s → encadenar último frame como imagen de entrada del siguiente.
- Receta validada: enhancer 320:328 APAGADO + wording cinematográfico a mano.
- Clip de prueba cartoon renderizado: assets/prueba_video_02_cartoon.mp4 (9.96 s, 1280x704, 25 fps, 6 scene changes >0.03; el clip realista previo tenia 22). Pendiente veredicto del usuario.
- Maratón estimado (cuando se autorice): 6 frames FLUX (~2-3 min) + 6 clips LTX-2 × ~22-27 min ≈ 2,2-2,7 h.