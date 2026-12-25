---
description: Ensambla los clips del episodio en el vídeo final (cadena, transiciones, voces Piper TTS)
agent: montador
---

Petición del usuario: $ARGUMENTS (por defecto: el episodio en curso según `produccion/estado_XXX.md`)

1. VERIFICAR la cadena en el tracker: orden de clips y continuidad (último frame de cada clip -> entrada del siguiente); alertar si falta un eslabón.
2. Ensamblar con ffmpeg: re-encode uniforme (mismo fps/resolución/codeco), transiciones suaves entre clips, salida `montajes/episodio_XXX.mp4`.
3. Voces (fase activada por el usuario): narración con Piper TTS local sincronizada por escena; iterar aunque suene imperfecta al principio.
4. PEDIR PERMISO antes de jobs largos; reportar duración final y abrir el archivo para que el usuario lo vea.
5. Generación SIEMPRE local; PROHIBIDO modelos en la nube.