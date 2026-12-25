# BIBLIA DE ESCENARIOS — La Carrera del Barrio

Memoria persistente del mundo (patrón Base/memory). La FIRMA VISUAL (en inglés) se reutiliza en TODOS los prompts de escena para continuidad del mundo. Cada localización lleva una FICHA imagen: `assets/fichas/loc_XX_nombre.png` (la "cara" de la localización, generada en estilo v4 cartoon y verificada por el `verificador`).

## LOC1 — Calle del barrio (ruta principal de la carrera)
- Rol: línea de salida, ruta principal, recta final.
- FIRMA VISUAL (EN): `a charming cobblestone neighborhood street in 3D cartoon style, warm golden hour light, colorful cartoon houses lining the street, vibrant saturated colors`
- Ficha: `assets/fichas/loc_01_calle.png` (pendiente)

## LOC2 — Mercado callejero (puestos)
- Rol: obstáculo y curso del atajo; donde Manchas huele el pasaje.
- FIRMA VISUAL (EN): `a lively street market with colorful cartoon market stalls and awnings along the cobblestone street, warm golden hour light, vibrant produce displays, stylized friendly cartoon crowd`
- Ficha: `assets/fichas/loc_02_mercado.png` (pendiente)

## LOC3 — Pasaje estrecho (el atajo)
- Rol: el paso por donde se cuela Rajar; estrecho, con polvo y dramático.
- FIRMA VISUAL (EN): `a narrow dusty alley between market stalls in 3D cartoon style, warm golden light shafts, cobblestone walls, cozy cluttered cartoon details`
- Ficha: `assets/fichas/loc_03_pasaje.png` (pendiente)

## LOC4 — Línea de meta y grada
- Rol: meta, multitud que celebra, hook de la revancha de Boreal.
- FIRMA VISUAL (EN): `a finish line arch on the cobblestone street with a cheering cartoon crowd on wooden bleachers, colorful bunting flags, warm golden hour glow, joyful vibrant cartoon atmosphere`
- Ficha: `assets/fichas/loc_04_meta.png` (pendiente)

## LOC-C1 — Casco antiguo de Cáceres (guion 002, ciudad real, UNESCO 1986)
- Rol: escenario completo de "La Carrera de la Ciudad Monumental": Plaza Mayor con soportales (salida y meta), calle empedrada entre palacios (ruta), allejo entre palacios (atajo), Arco de la Estrella (clímax).
- FIRMA VISUAL (EN): `UNESCO World Heritage medieval Spanish old town in 3D cartoon style, narrow cobblestone streets, whitewashed facades with stone-framed windows, stone palace-fortress facades with heraldic shields, medieval stone towers above red-tiled roofs, stone arcades of the main plaza, vibrant saturated colors, warm golden hour glow`
- Hitos ancla (investigación): Plaza Mayor + Torre de Bujaco, palacios con escudos (Ovando, Golfines de Abajo, las Veletas), Arco de la Estrella gótico, allejos medievales.
- Fotos de referencia: `referencias/caceres/` (15 archivos; la noche reservada para guion 003) + 8 Street View limpias de la Plaza Mayor en `referencias/caceres/streetview/` (plaza_mayor_sv_01..08.png, 1024x576, 25-dic; referencia de arquitectura para los frames de la plaza, NO base img2img).
- Ficha: `assets/fichas/loc_c1_caceres.png` (pendiente, Fase 2)

---
## Reglas del mundo
1. El mundo es FIJO: golden hour, colores cálidos y vivos, estilo 3D cartoon Pixar. La luz no cambia entre escenas ni episodios.
2. Cada prompt de escena arrastra la firma de su localización (LOC1-LOC4 o LOC-C1) después del sujeto personaje.
3. Las fichas son identidad: el `verificador` compara cada escena con la ficha de su localización antes de aprobarla.
4. Localizaciones nuevas (secuelas) se añaden aquí ANTES de generar, nunca se improvisan a mitad de escena.
5. LOC1-LOC4 (barrio) y LOC-C1 (Cáceres) son mundos alternativos: guion 002 usa SOLO LOC-C1; guion 001 queda superseded y no se produce.