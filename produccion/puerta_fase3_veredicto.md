# PUERTA DE LA FASE 3 — VEREDICTO DE ANCLAJE DE IDENTIDAD (para revision humana del director)

Guion 002 "La Carrera de la Ciudad Monumental" (Caceres). Fecha: 26-dic-2026 06:45.
La revision humana del director MANDA sobre el QC de vision automatico (precedencia establecida en la Fase 2 con LOC-C1).

## QUE SE HA PROBADO (4 experimentos controlados de anclaje con IPAdapter sobre SDXL)

| Exp | Peso IPAdapter | Prompt | Denoise | Frame | Veredicto QC vision | Score |
|---|---|---|---|---|---|---|
| E1 | 0.75 | 6 razas (escena completa) | 0.8 | `assets/frames/escena_01_anclaje_ipadapter.png` | DERIVA TOTAL | 2/10 |
| E2 | 1.0 | 6 razas (escena completa) | 0.8 | `assets/frames/escena_01_anclaje_ipadapter_e2.png` | DERIVA TOTAL | 2/10 |
| E3 | 1.0 | 1 solo personaje (Rajar) | 0.8 | `assets/frames/escena_01_anclaje_ipadapter_e3.png` | DERIVA TOTAL | 2/10 |
| E4 | 1.0 | 1 solo personaje (Rajar) | 0.5 | `assets/frames/escena_01_anclaje_ipadapter_e4.png` | DERIVA TOTAL | 2/10 |

Todos los renders fueron tecnicamente perfectos (sin errores, logs limpios, ~28-35 s cada uno). El problema NO es tecnico: es de identidad.

## QUE DICE EL QC DE VISION (resumen de los informes crudos)

- El estilo 3D cartoon Pixar y los colores calidos SIEMPRE se preservan (el mundo cartoon esta bien).
- El pelaje blanco y negro con marcas de border collie, la forma de la nariz y la expresion de los ojos SI transmiten algo de Rajar (mejora parcial en E3 y E4).
- PERO la identidad completa no llega: los perros se ven "husky-like", la postura y el cuerpo no coinciden con la ficha, y en E4 la anatomía sale mal (cola y patas de perro en vez de cuerpo humano de la biblia).
- Ojo: 4 veredictos automaticos consecutivos con el mismo score 2 y descripciones que varian entre pasadas senalan que el QC de vision (qwen2.5-vl-7b) puede ser poco fiable para juzgar identidad de personajes cartoon. Su valor aqui es orientativo, no definitivo.

## REFRENCIA DE IDENTIDAD (la ficha contra la que se compara todo)

`assets/fichas/ficha_01_rajar.png` (1024x1024) — Rajar, el border collie pequeno, protagonista del guion.

## OPCIONES PARA EL DIRECTOR (elige una)

**Opcion A — Redesign de las fichas (recomendada si quieres seguir con IPAdapter):**
Redisenar las 6 fichas de personaje con un retrato de cabeza grande y la cara bien visible (menos cuerpo, mas rostro), que es la senal que mejor captura IPAdapter-plus. Costo: 6 imagenes SDXL (~2 min cada una) + re-QC + reintento del anclaje. Beneficio esperado: la cara si se transmite.

**Opcion B — FaceID de IPAdapter (mas preciso, pero pendiente por tu decision):**
El nodo FaceID de IPAdapter usa insightface y esta pensado para rostros humanos reales; sobre caras cartoon 3D su effectiveness es incierta y requiere instalar modelos extra (~875 MB). Lo difirio tu el 26-dic. Solo lo recomendaria si la opcion A falla.

**Opcion C — Aceptar los frames actuales (la mas rapida):**
Mirar los 4 frames con tus ojos y decidir si el grado de semejanza con Rajar te basta para la escena 01. Si te bastan, se continua la Fase 3 con el flujo E4 (denoise 0.5, que es el que mejor cara dio) y se procede a las otras 5 escenas. El QC de vision podria estar siendo demasiado stricto.

## MI RECOMENDACION

**Opcion C primero, con una mirada de 30 segundos:** abre `assets/frames/escena_01_anclaje_ipadapter_e4.png` y `assets/fichas/ficha_01_rajar.png` lado a lado. Si ves que "es Rajar pero con otra postura", acepta y continuamos. Si ves que "no es el mismo perro", ve a la Opcion A (redesign de fichas con cabeza grande). La Opcion B guardala para el final.

---
*Generado automaticamente por el agente Coordinator durante la ventana de trabajo autonomo de 8h. Informes completos de cada experimento en `produccion/qc_anclaje_e1.md`, `qc_anclaje_e1_retest.md`, `qc_anclaje_e2.md`, `qc_anclaje_e3.md`, `qc_anclaje_e4.md`. Registro detallado en `produccion/estado_001.md` items 10-13.*
