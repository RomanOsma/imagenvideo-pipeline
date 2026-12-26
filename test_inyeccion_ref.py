# Validacion offline del parche de inyeccion de prompt (sin ComfyUI ni VRAM)
import json
import os
import sys

sys.path.insert(0, os.path.join(os.getcwd(), ".opencode", "skills", "comfy-artista"))
import generar_comfy as g

RUTA_FLUJO = os.path.join("flujos", "flux_ref_test_api.json")
with open(RUTA_FLUJO, "r", encoding="utf-8") as f:
    wf = json.load(f)

PROMPT_PRUEBA = "ESCENA_DE_PRUEBA_E1"

pos, neg = g.encontrar_nodos_positivos(wf)
print("positivos detectados:", sorted(pos))
print("negativos detectados:", sorted(neg))

assert "41" in pos, "FALLO: el encoder positivo (41) no se detecta"
assert "43" not in pos, "FALLO: el encoder negativo (43) se filtra a positivos"
assert "57" in pos, "FALLO: ReferenceMultiLatent (57) deberia estar en positivos"

wf2 = g.inyectar_prompt_en_flujo(json.loads(json.dumps(wf)), PROMPT_PRUEBA, None)

assert wf2["41"]["inputs"]["clip_l"] == PROMPT_PRUEBA, "FALLO: clip_l de 41 no inyectado"
assert wf2["41"]["inputs"]["t5xxl"] == PROMPT_PRUEBA, "FALLO: t5xxl de 41 no inyectado"
assert "photorealistic" in wf2["43"]["inputs"]["clip_l"], "FALLO: el negativo (43) fue sobreescrito"
assert "photorealistic" in wf2["43"]["inputs"]["t5xxl"], "FALLO: el negativo (43) fue sobreescrito"
assert wf2["31"]["inputs"]["seed"] != 1, "FALLO: la semilla no se randomizo"

# Verificar que las 7 imagenes de referencia existen en el input dir de ComfyUI
input_dir = g.COMFY_INPUT_DIR
faltan = []
for nid in ("50", "51", "52", "53", "54", "55", "56"):
    nombre = wf2[nid]["inputs"]["image"]
    if not os.path.exists(os.path.join(input_dir, nombre)):
        faltan.append(nombre)
assert not faltan, f"FALLO: faltan imagenes en el input dir: {faltan}"

# Verificar integridad estructural del flujo (enlaces a nodos existentes)
for nid, datos in wf2.items():
    for clave, valor in datos.get("inputs", {}).items():
        if isinstance(valor, list) and len(valor) == 2 and isinstance(valor[0], str):
            assert valor[0] in wf2, f"FALLO: el nodo {nid} enlaza a {valor[0]} que no existe"

print("OK: inyeccion de prompt correcta, negativo intacto, semilla randomizada, 7 refs presentes, enlaces validos")
