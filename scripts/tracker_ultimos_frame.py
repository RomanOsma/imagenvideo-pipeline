# scripts/tracker_ultimos_frame.py
# Mantiene actualizada la línea 25-27 del estado_001.md con el último frame guardado por clip.
# Uso: python .\scripts\tracker_ultimos_frame.py --clip assets\videos\clip_01.mp4 --ultimate-frame assets\frames\ultimo_frame_ref.png
# - CWD debe ser la raíz del proyecto.
# - Formato ASCII puro. Agrega línea al final si no hay, o la reemplaza.

import argparse, pathlib, os, sys
from pathlib import Path

RAIZ = pathlib.Path(".").resolve()

def main():
    p = argparse.ArgumentParser(description="Actualiza tracker estado_001.md con último frame")
    p.add_argument("--clip", required=True, help="Ruta al clip .mp4 generado (relativo a RAIZ)")
    p.add_argument("--ultimate-frame", required=True, help="Ruta a la imagen del último frame guardado")
    args = p.parse_args()

    clip = RAIZ / args.clip
    uf = RAIZ / args.ultimate_frame

    # Leer tracker actual
    tracker = RAIZ / "produccion" / "estado_001.md"
    if not tracker.exists():
        print(f"❌ Tracker no encontrado: {tracker}"); return

    contenido = tracker.read_text(encoding="utf-8")

    # Buscar la línea 26 (aprox): "26. PAGINA HTML DE CAPACIDADES CREADA..."
    # Queremos insertar o reemplazar la línea 28 (después de la item 26) con los datos del clip
    # Patrón genérico: buscar "ULTIMO FRAME" o "ULTIMO CLI" en el bloque de items
    # Si no hay, la añadimos al final del bloque activo.

    nueva_linea = f"    📁 Clip generado: {clip.name} | Último frame guardado: {uf.name}"

    # Insertar después de la línea que contenga "PAGINA HTML" o al final del bloque de items 23-26
    # Estrategia: reemplazar la última línea vacía o insertar al final del archivo si no hay patrón
    lineas = contenido.split("\n")

    # Buscar índice de la última línea que empiece con número de item (23., 24., 25., 26.)
    idx_insert = None
    for i, line in enumerate(lineas):
        stripped = line.strip()
        if stripped.startswith(("23.", "24.", "25.", "26.")) or (stripped.startswith("2") and "." in stripped[:3]):
            # Guardar el índice más cercano al final del bloque de items
            idx_insert = i

    if idx_insert is not None:
        # Insertar después de ese item
        lineas.insert(idx_insert + 1, nueva_linea)
    else:
        # Fallback: añadir al final del archivo (antes del footer si hay)
        # Quitar línea final vacía si es necesario
        if lineas and lineas[-1].strip() == "":
            lineas.pop()
        lineas.append(nueva_linea)

    nuevo_contenido = "\n".join(lineas)

    # Verificar que el nuevo contenido no rompa el formato ASCII (sin tildes, sin guiones largos)
    # Sustituir cualquier caracter no ASCII por su equivalencia simple
    def limpia_ascii(texto):
        # Sustituir guiones largos por -- y tildes por su versión simple
        replacements = {
            '\u2013': '-',   # en dash
            '\u2014': '--',  # em dash
            '\u2018': "'",   # left single quote
            '\u2019': "'",   # right single quote
            '\u201c': '"',   # left double quote
            '\u201d': '"',   # right double quote
            '\u2026': '...', # ellipsis
        }
        for k, v in replacements.items():
            texto = texto.replace(k, v)
        return texto

    nuevo_contenido_limpio = limpia_ascii(nuevo_contenido)

    if nuevo_contenido_limpio != contenido:
        # Hay cambios por normalizar, guardar la versión limpia
        with open(tracker, "w", encoding="ascii", newline="\n") as f:
            f.write(nuevo_contenido_limpio)
        print(f"✔ Tracker actualizado y normalizado a ASCII puro: {tracker.name}")
    else:
        # Ya está limpio, escribir directamente
        with open(tracker, "w", encoding="ascii", newline="\n") as f:
            f.write(contenido)
        print(f"✔ Tracker escrito (ya ASCII): {tracker.name}")

if __name__ == "__main__":
    main()