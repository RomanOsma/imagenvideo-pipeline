# QC LUGARES — imágenes cartoon de Cáceres (nano banana online, guion 002)

Fecha: 25-dic-2026 23:35 | Método: `qc_lugares.py` (ciclo regla de oro: Strata off → LM Studio vision → Strata on) | Modelo: `qwen2.5-vl-7b-instruct-abliterated`, 1 imagen por llamada.

Objetivo: validar que estas imágenes sirvan como ancla visual cartoon de la localización LOC-C1 (casco antiguo de Cáceres) para los frames de las 6 escenas. Contexto: la ficha LOC-C1 generada con FLUX quedó FALLO ESTILO dos veces (fotorrealista); FLUX está sesgado a lo fotográfico.

## Veredictos por imagen
### 1. `image_15ad64e4.jpeg`
- VEREDICTO: **APROBADO**
- DESCRIPCION: Puerta de entrada a un callejón del casco antiguo de Cáceres.
- MOTIVO: La imagen es una ilustración vibrante y saturada con formas suaves y cálidas, sin detalles texturales realistas ni efectos de lente. Representa arcos de piedra, torres medievales, fachadas blanqueadas con ventanas enmarcadas en piedra, y calles adoquinadas, todos elementos reconocibles del casco antiguo de Cáceres.
- SUGERENCIA: Ninguna
- RESPUESTA CRUDA DEL MODELO (auditoría):
  > VEREDICTO: APROBADO
  > MOTIVO: La imagen es una ilustración vibrante y saturada con formas suaves y cálidas, sin detalles texturales realistas ni efectos de lente. Representa arcos de piedra, torres medievales, fachadas blanqueadas con ventanas enmarcadas en piedra, y calles adoquinadas, todos elementos reconocibles del casco antiguo de Cáceres.
  > DESCRIPCION: Puerta de entrada a un callejón del casco antiguo de Cáceres.
  > SUGERENCIA: Ninguna

### 2. `image_1bb255ce.jpeg`
- VEREDICTO: **FALLO ESTILO**
- DESCRIPCION: Vista de una plaza con escaleras y edificios históricos.
- MOTIVO: La imagen no cumple con el estilo de un dibujo animado, ya que presenta detalles realistas y texturas detalladas, además de una luz y sombras muy realistas.
- SUGERENCIA: Ninguna
- RESPUESTA CRUDA DEL MODELO (auditoría):
  > VEREDICTO: FALLO ESTILO
  > MOTIVO: La imagen no cumple con el estilo de un dibujo animado, ya que presenta detalles realistas y texturas detalladas, además de una luz y sombras muy realistas.
  > DESCRIPCION: Vista de una plaza con escaleras y edificios históricos.
  > SUGERENCIA: Ninguna

### 3. `image_210fe4a7.jpeg`
- VEREDICTO: **FALLO ESTILO**
- DESCRIPCION: Vista de una calle empedrada con arcos y edificios de piedra.
- MOTIVO: La imagen no cumple con el estilo de un dibujo animado, ya que presenta detalles realistas y texturas detalladas, lo que la hace parecer una fotografía.
- SUGERENCIA: Ajustar el estilo para que sea más caricaturesco y menos realista.
- RESPUESTA CRUDA DEL MODELO (auditoría):
  > VEREDICTO: FALLO ESTILO
  > MOTIVO: La imagen no cumple con el estilo de un dibujo animado, ya que presenta detalles realistas y texturas detalladas, lo que la hace parecer una fotografía.
  > DESCRIPCION: Vista de una calle empedrada con arcos y edificios de piedra.
  > SUGERENCIA: Ajustar el estilo para que sea más caricaturesco y menos realista.

### 4. `image_8107c7b.jpeg`
- VEREDICTO: **APROBADO**
- DESCRIPCION: Plaza principal con edificio del ayuntamiento y arquitectura histórica.
- MOTIVO: La imagen cumple con el estilo de un dibujo animado, con colores vibrantes y formas suaves, y representa correctamente la arquitectura del antiguo pueblo de Cáceres, con detalles como los arcos de piedra y las ventanas con marcos de piedra.
- SUGERENCIA: Ninguna
- RESPUESTA CRUDA DEL MODELO (auditoría):
  > VEREDICTO: APROBADO
  > MOTIVO: La imagen cumple con el estilo de un dibujo animado, con colores vibrantes y formas suaves, y representa correctamente la arquitectura del antiguo pueblo de Cáceres, con detalles como los arcos de piedra y las ventanas con marcos de piedra.
  > DESCRIPCION: Plaza principal con edificio del ayuntamiento y arquitectura histórica.
  > SUGERENCIA: Ninguna

### 5. `image_e58b362a.jpeg`
- VEREDICTO: **APROBADO**
- DESCRIPCION: Plaza principal con torre y arcos de piedra, típica de Caceres.
- MOTIVO: La imagen es una ilustración vibrante y saturada con formas suaves y cálidas, sin detalles texturales realistas ni texturas de lente. Representa correctamente la arquitectura del antiguo Caceres con arcos de piedra, torres medievales, fachadas blanqueadas con ventanas enmarcadas en piedra y tejados rojos. No hay personas ni artefactos visibles.
- SUGERENCIA: Ninguna
- RESPUESTA CRUDA DEL MODELO (auditoría):
  > VEREDICTO: APROBADO
  > MOTIVO: La imagen es una ilustración vibrante y saturada con formas suaves y cálidas, sin detalles texturales realistas ni texturas de lente. Representa correctamente la arquitectura del antiguo Caceres con arcos de piedra, torres medievales, fachadas blanqueadas con ventanas enmarcadas en piedra y tejados rojos. No hay personas ni artefactos visibles.
  > DESCRIPCION: Plaza principal con torre y arcos de piedra, típica de Caceres.
  > SUGERENCIA: Ninguna

## Tabla resumen
| Imagen | Veredicto | Qué muestra |
|---|---|---|
| `image_15ad64e4.jpeg` | APROBADO | Puerta de entrada a un callejón del casco antiguo de Cáceres. |
| `image_1bb255ce.jpeg` | FALLO ESTILO | Vista de una plaza con escaleras y edificios históricos. |
| `image_210fe4a7.jpeg` | FALLO ESTILO | Vista de una calle empedrada con arcos y edificios de piedra. |
| `image_8107c7b.jpeg` | APROBADO | Plaza principal con edificio del ayuntamiento y arquitectura histórica. |
| `image_e58b362a.jpeg` | APROBADO | Plaza principal con torre y arcos de piedra, típica de Caceres. |

## Veredicto global y propuesta
**3/5 APROBADAS**. Candidatas a sustituir la ficha LOC-C1 actual (fotorrealista con FLUX):
- `image_15ad64e4.jpeg` — Puerta de entrada a un callejón del casco antiguo de Cáceres.
- `image_8107c7b.jpeg` — Plaza principal con edificio del ayuntamiento y arquitectura histórica.
- `image_e58b362a.jpeg` — Plaza principal con torre y arcos de piedra, típica de Caceres.
Propuesta: elegir la que muestre más hitos de Cáceres → copiarla a `assets/fichas/loc_c1_caceres.png` → re-QC de la ficha → puerta de usuario de la Fase 2.
