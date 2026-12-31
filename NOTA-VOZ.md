# Nota: Voz para agentes de OpenCode — reutilizable en este proyecto

## Qué se ha hecho

Se ha creado el proyecto `D:\proyectos\Voz\` que da voz a los agentes y subagentes de OpenCode en **todos los proyectos** de `D:\proyectos`, incluido `ImagenVideo`.

El plugin está registrado en la configuración global de OpenCode, así que **no hace falta tocar nada en este proyecto**: ya está disponible.

## Cómo usarlo en ImagenVideo

Desde cualquier carpeta de OpenCode (TUI o Desktop):

- `/voz on` — activa la voz del agente
- `/voz off` — la silencia
- `/voz perfil ximena-amiga` — voz online rápida (Edge TTS, sin usar tu GPU ni VRAM)
- `/voz perfil qwen-acento-caracter` — voz local joven (Qwen3-TTS, usa CPU y ~4 GB RAM, sin VRAM)
- `D:\proyectos\Voz\voz.bat decir "Hola Román"` — prueba de voz sin agente

## Arranque y detención

```
D:\proyectos\Voz\arrancar.bat   # levanta el servidor de voz y push-to-talk (ALT)
D:\proyectos\Voz\detener.bat    # apaga todo
```

## Regla de VRAM (importante para este proyecto)

- **Edge TTS (ximena-amiga):** va por la nube, no toca la GPU ni la VRAM de la RX 7800 XT. Compatible con Strata y ComfyUI funcionando.
- **Qwen3-TTS (qwen-acento-caracter):** corre en CPU y RAM local, **no usa GPU ni VRAM**. No compite con Strata ni con ComfyUI por los 16 GB de VRAM.

## Archivos del proyecto de voz

Todo vive en `D:\proyectos\Voz/`:

- `MANUAL-COMPLETO.md` — biblia completa de cero a cien
- `LEEME.md` — guía rápida
- `arrancar.bat` / `detener.bat` — inicio y parada de todo
- `plugin/server.js` — plugin de OpenCode (solo habla en respuestas finales)
- `motor.py`, `voz_servidor.py`, `voz_cli.py`, `voz.bat`
- `perfiles.json`, `entrada.json`, `push_to_talk.py`, `micro.bat`
- `modelos/` — modelos locales (kokoro, whisper, qwen3) sin subirse a git

## Próximos pasos pendientes (proyecto Voz)

- Envío automático con Enter al soltar ALT en el push-to-talk (ahora se pulsa Enter manualmente)
- Comparación de configuraciones de Bat Strata (pospuesta para mañana)

---

Última actualización: 2026-12-30. Voz activa por defecto: `ximena-amiga`.
