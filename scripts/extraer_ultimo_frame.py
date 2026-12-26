# ==============================================================
#  extraer_ultimo_frame.py - Extrae el ULTIMO frame de un video
#  .mp4 (AV1 o H.264) y lo guarda como PNG.
#
#  Pieza clave de la cadena de clips LTX-2 del guion 002: cada
#  clip empieza en el ultimo frame del anterior (encadenado por
#  ultimo frame, regla anti-deriva del guion).
#
#  Uso (CWD = raiz del proyecto):
#    py scripts/extraer_ultimo_frame.py --mp4 assets/clips/clip_01.mp4 --salida assets/frames/entrada_e2.png
#
#  Dependencias: imageio + imageio-ffmpeg (instaladas el 26-dic).
#  El binario ffmpeg empaquetado decodifica AV1 via libaom-av1
#  (verificado el 26-dic: ffmpeg -codecs lista libaom-av1).
# ==============================================================

import argparse
import os
import sys

import imageio
from PIL import Image


def main():
    parser = argparse.ArgumentParser(
        description="Extrae el ultimo frame de un video .mp4 y lo guarda como PNG"
    )
    parser.add_argument("--mp4", required=True, help="Ruta del video de entrada")
    parser.add_argument("--salida", required=True, help="Ruta del PNG de salida")
    args = parser.parse_args()

    if not os.path.exists(args.mp4):
        print(f"[ERROR] No existe el video: {args.mp4}")
        sys.exit(1)

    reader = imageio.get_reader(args.mp4)
    ultimo = None
    n_frames = 0
    for frame in reader:
        ultimo = frame
        n_frames += 1
    reader.close()

    if ultimo is None:
        print("[ERROR] El video no tiene frames legibles.")
        sys.exit(1)

    os.makedirs(os.path.dirname(os.path.abspath(args.salida)), exist_ok=True)
    Image.fromarray(ultimo).save(args.salida)
    alto, ancho = ultimo.shape[0], ultimo.shape[1]
    print(f"[OK] Ultimo frame extraido: {args.salida} ({n_frames} frames leidos, {ancho}x{alto})")


if __name__ == "__main__":
    main()