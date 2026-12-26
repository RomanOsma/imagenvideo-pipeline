# -*- coding: ascii -*-
"""
Validacion OFFLINE (corregida) del flujo flux_ref_test_api.json contra los modulos
REALES del servidor ComfyUI, sin arrancar el servidor y sin cargar modelos.

Correcciones respecto a la primera version:
  (1) El servidor resuelve los inputs de un nodo v3 asi (execution.py:get_input_data):
          valid_inputs = class_def.INPUT_TYPES()
          valid_inputs, hidden, v3_data = _io.get_finalized_class_inputs(valid_inputs, inputs)
          ... get_input_info(class_def, x, valid_inputs)   <-- con el dict FINALIZADO
      La expansion autogrow "images" -> "images.image0..N" ocurre en get_finalized_class_inputs,
      NO en el INPUT_TYPES() crudo. El test anterior consultaba el dict equivocado.
  (2) CLIPTextEncodeFlux vive en comfy_extras/nodes_flux.py y ReferenceMultiLatent en
      comfy_extras/nodes_edit_model.py. El mapping de nodes.py solo tiene el nucleo; por eso
      dava falsos negativos. Importamos los modulos extras reales.
"""
import sys, json, asyncio

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

COMFY = r"C:\Users\roman\AppData\Local\Comfy-Desktop\ComfyUI-Installs\ComfyUI\ComfyUI"
sys.path.insert(0, COMFY)
FLOW = r"D:\proyectos\ImagenVideo\flujos\flux_ref_test_api.json"

print("=" * 70)
print("[1/5] Importando modulos reales del servidor ...")
print("=" * 70)
try:
    from nodes import NODE_CLASS_MAPPINGS
    from comfy_api.latest import _io
    from comfy_execution.graph import get_input_info
    from comfy_execution.graph_utils import is_link
    from comfy_extras import nodes_edit_model   # ReferenceMultiLatent
    from comfy_extras import nodes_flux         # CLIPTextEncodeFlux
    print("    OK: nucleo + extras (flux, edit_model) importados.")
except Exception as e:
    print("    ERROR al importar:", type(e).__name__, e)
    sys.exit(2)

print()
print("=" * 70)
print("[2/5] Cargando el flujo y localizando el nodo ReferenceMultiLatent ...")
print("=" * 70)
with open(FLOW, "r", encoding="utf-8") as f:
    prompt = json.load(f)
ref_nodes = {nid: nd for nid, nd in prompt.items() if nd.get("class_type") == "ReferenceMultiLatent"}
if len(ref_nodes) != 1:
    print("    ERROR: se esperaba 1 ReferenceMultiLatent, hay", len(ref_nodes)); sys.exit(3)
nid57, nd57 = next(iter(ref_nodes.items()))
inputs57 = nd57["inputs"]
RML = nodes_edit_model.ReferenceMultiLatent
print("    Nodo ReferenceMultiLatent =", nid57, "| claves en el prompt:", len(inputs57))

print()
print("=" * 70)
print("[3/5] Resolucion del nodo 57 con el camino REAL (dict finalizado) ...")
print("=" * 70)
raw_inputs = RML.INPUT_TYPES()
raw_image_keys = [k for k in list(raw_inputs.get("required", {})) + list(raw_inputs.get("optional", {})) if k.startswith("images.")]
print("    Claves 'images.*' en el INPUT_TYPES() CRUDO:", len(raw_image_keys), "(se expande despues)")

finalized, hidden, v3_data = _io.get_finalized_class_inputs(raw_inputs, inputs57)
fin_optional = list(finalized.get("optional", {}))
fin_required = list(finalized.get("required", {}))
fin_image_keys = [k for k in fin_optional + fin_required if k.startswith("images.")]
print("    Claves 'images.*' en el dict FINALIZADO:", len(fin_image_keys))
print("    Muestra finalizada:", fin_image_keys[:9])
dynamic_paths = v3_data.get("dynamic_paths", {})
print("    dynamic_paths resueltos:", len(dynamic_paths), "->", sorted(dynamic_paths.keys()))

resolved, missing = [], []
for x in inputs57:
    _, category, info = get_input_info(RML, x, finalized)
    if category is None:
        missing.append(x)
    else:
        resolved.append((x, category, is_link(inputs57[x])))
print()
print("    CLAVES RESUELTAS (%d):" % len(resolved))
for x, cat, link in sorted(resolved):
    print("      %-16s -> %-9s (link=%s)" % (x, cat, link))
print("    CLAVES MISSING (%d):" % len(missing), missing if missing else "ninguna")

expected_img = {"images.image%d" % i for i in range(7)}
got_img = {x for x, _, _ in resolved if x.startswith("images.")}
ok_imgs = expected_img.issubset(got_img)
ok_res = "resolution" in {x for x, _, _ in resolved}
print()
print("    7 imagenes autogrow resueltas:", ok_imgs)
print("    'resolution' resuelta        :", ok_res)

print()
print("=" * 70)
print("[4/5] class_type de los 16 nodos contra el mapping REAL (nucleo + extras) ...")
print("=" * 70)
# Mapping amalgamado: nucleo (nodes.py) + las clases de los extras que usa el flujo.
full_mapping = dict(NODE_CLASS_MAPPINGS)
full_mapping["CLIPTextEncodeFlux"] = nodes_flux.CLIPTextEncodeFlux
full_mapping["ReferenceMultiLatent"] = RML
bad = [(nid, nd.get("class_type")) for nid, nd in prompt.items() if nd.get("class_type") not in full_mapping]
print("    Nodos totales:", len(prompt))
print("    class_type NO encontrados:", bad if bad else "ninguno")

print()
print("=" * 70)
print("[5/5] Comprobacion de coherencia de las referencias (orden loc-card primero) ...")
print("=" * 70)
# images.image0 debe ser la ficha de localizacion (dimensiona el latente vacio).
image_keys = [k for k in inputs57 if k.startswith("images.")]
order = [(k, inputs57[k]) for k in sorted(image_keys, key=lambda s: int(s.removeprefix("images.image")))]
print("    Orden de referencias (image0 primero):")
for k, link in order:
    src_node = link[0]
    title = prompt[src_node].get("_meta", {}).get("title", "?")
    print("      %-14s <- nodo %s  (%s)" % (k, src_node, title[:40]))
ok_first = order and order[0][0] == "images.image0"

print()
print("=" * 70)
veredicto = ok_imgs and ok_res and not missing and not bad
print("VEREDICTO OFFLINE:", "PASS" if veredicto else "FAIL")
print("=" * 70)
sys.exit(0 if veredicto else 1)