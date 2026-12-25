---
description: Control de calidad de los assets del episodio (mecánicas ffmpeg + visión contra fichas)
agent: coordinator
---

Petición del usuario: $ARGUMENTS (por defecto: todos los assets del episodio en curso según `produccion/estado_XXX.md`)

1. El `revisor` ejecuta métricas ffmpeg por clip (cambios de escena >0.03 como métrica de movimiento real, duración, resolución, fps) y verifica la CADENA de continuidad (último frame de cada clip = imagen de entrada del siguiente).
2. El `verificador` (visión LM Studio) compara cada imagen y clip contra las fichas de `bibles/`: identidad de raza, cuerpo humano con proporciones naturales, pelaje en extremidades, localización correcta, y deriva a forma animal (transformación a mitad de escena).
3. Veredicto por asset en español: OK / DERIVA DE IDENTIDAD / FALLO DE ANATOMÍA / ESTÁTICO / CONTINUIDAD ROTA, con explicación breve y corrección de prompt sugerida.
4. Escribir el informe en `produccion/qc_XXX.md` y actualizar el tracker `produccion/estado_XXX.md`.
5. PROPONER el bucle de corrección para los assets fallidos (el director corrige el prompt; regeneración con permiso del usuario).