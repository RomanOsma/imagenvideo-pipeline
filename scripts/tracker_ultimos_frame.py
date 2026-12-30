# ==============================================================
#  tracker_ultimos_frame.py - Registro idempotente de clips y
#  ultimos frames en produccion/estado_001.md.
#
#  Uso (CWD = raiz del proyecto):
#    py scripts/tracker_ultimos_frame.py --clip assets/clips/clip_01.mp4 ^
#       --ultimo-frame assets/frames/entrada_e2.png
#
#  Mantiene una seccion al final del tracker con una linea por
#  clip. No reescribe ni normaliza el resto del documento (UTF-8).
#  Salida de consola 100% ASCII (Windows cp1252).
# ==============================================================
import argparse
import pathlib
import sys

RAIZ = pathlib.Path(".").resolve()
TRACKER = RAIZ / "produccion" / "estado_001.md"
MARCA = "## Registro automatico de ultimos frames"


def main():
    p = argparse.ArgumentParser(description="Registra clip y ultimo frame en el tracker")
    p.add_argument("--clip", required=True, help="Ruta al clip .mp4 (relativa a la raiz)")
    p.add_argument("--ultimo-frame", required=True, help="Ruta al ultimo frame guardado")
    args = p.parse_args()

    clip_rel = args.clip.replace("\\", "/")
    uf_rel = args.ultimo_frame.replace("\\", "/")
    if not (RAIZ / clip_rel).exists():
        print(f"[ERROR] No existe el clip: {clip_rel}")
        sys.exit(1)
    if not (RAIZ / uf_rel).exists():
        print(f"[ERROR] No existe el ultimo frame: {uf_rel}")
        sys.exit(1)

    if not TRACKER.exists():
        print(f"[ERROR] No existe el tracker: {TRACKER}")
        sys.exit(1)

    contenido = TRACKER.read_text(encoding="utf-8")
    if not contenido.endswith("\n"):
        contenido += "\n"
    lineas = contenido.splitlines()
    nueva_linea = f"- {clip_rel} -> {uf_rel}"

    # Localizar la seccion marcada
    inicio = None
    for i, linea in enumerate(lineas):
        if linea.strip() == MARCA:
            inicio = i
            break

    if inicio is None:
        lineas.append("")
        lineas.append(MARCA)
        lineas.append(nueva_linea)
    else:
        fin = len(lineas)
        for j in range(inicio + 1, len(lineas)):
            if lineas[j].startswith("## "):
                fin = j
                break
        # Reemplazar si ya existe una entrada para este clip
        reemplazado = False
        for j in range(inicio + 1, fin):
            if lineas[j].startswith(f"- {clip_rel} ->"):
                lineas[j] = nueva_linea
                reemplazado = True
                break
        if not reemplazado:
            # Insertar al final de la seccion (antes de la siguiente cabecera)
            lineas.insert(fin, nueva_linea)

    TRACKER.write_text("\n".join(lineas) + "\n", encoding="utf-8")
    print(f"[OK] Registrado: {clip_rel} -> {uf_rel}")


if __name__ == "__main__":
    main()
