# ==============================================================
#  hoja_contacto.py - Genera una hoja de contacto (grid de
#  thumbnails con timestamps) para un clip LTX-2 ya renderizado.
#
#  Uso (CWD = raiz del proyecto):
#    py scripts/hoja_contacto.py --clip assets/clips/clip_01_e1_salida.mp4 ^
#       --out assets/qc/clip_01_hoja.png [--cada 2]
#
#  Dependencias: imageio + imageio-ffmpeg + Pillow (instaladas).
#  El binario ffmpeg empaquetado decodifica AV1 via libaom-av1.
# ==============================================================

import argparse
import os
import sys

import imageio
from PIL import Image, ImageDraw, ImageFont


def main():
    parser = argparse.ArgumentParser(
        description="Hoja de contacto QC para clips LTX-2"
    )
    parser.add_argument("--clip", required=True, help="Ruta del clip .mp4 (relativa a la raiz)")
    parser.add_argument("--out", required=True, help="Ruta del PNG de salida (relativa a la raiz)")
    parser.add_argument("--cada", type=int, default=1, help="Segunda entre samples (default 1)")
    args = parser.parse_args()

    clip = args.clip
    out = args.out

    if not os.path.exists(clip):
        print(f"[ERROR] No existe el clip: {clip}")
        sys.exit(1)

    reader = imageio.get_reader(clip)
    meta = reader.get_meta_data()
    fps = meta.get("fps", 25) or 25
    paso = max(1, int(round(fps * args.cada)))  # frames entre samples

    thumbs = []  # (timestamp, imagen PIL ya escalada)
    i = 0
    for frame in reader:
        if i % paso == 0:
            img = Image.fromarray(frame)
            # Escalar a alto fijo 68 px manteniendo proporcion
            alto = 68
            ratio = alto / img.height
            ancho = max(1, int(img.width * ratio))
            thumbs.append((i / fps, img.resize((ancho, alto), Image.LANCZOS)))
        i += 1
    reader.close()

    if not thumbs:
        print("[ERROR] El clip no tiene frames legibles.")
        sys.exit(1)

    # Grid horizontal
    thumb_w = max(t.width for t, in [(th[1],) for th in thumbs]) if thumbs else 120
    total_w = sum(t.width for _, t in thumbs) + 10 * (len(thumbs) + 1)
    total_h = 68 + 34
    canvas = Image.new("RGB", (total_w, total_h), (20, 20, 30))
    draw = ImageDraw.Draw(canvas)

    font = None
    try:
        font = ImageFont.truetype("C:/Windows/Fonts/Arial.ttf", 10)
    except OSError:
        font = None

    # Titulo
    titulo = f"Hoja de contacto: {os.path.basename(clip)} ({len(thumbs)} samples cada {args.cada}s)"
    draw.text((10, 4), titulo, fill=(232, 179, 76), font=font)

    x = 10
    for ts, img in thumbs:
        canvas.paste(img, (x, 22))
        if font:
            draw.text((x, 22 + 68 + 4), f"{ts:.1f}s", fill=(180, 180, 180), font=font)
        x += img.width + 10

    os.makedirs(os.path.dirname(os.path.abspath(out)) or ".", exist_ok=True)
    canvas.save(out)
    print(f"[OK] Hoja de contacto guardada en {out} ({len(thumbs)} samples, "
          f"{meta.get('duration', 0):.1f}s de clip)")


if __name__ == "__main__":
    main()
