# scripts/hoja_contacto.py
# Genera hoja de contacto (frames de QC) para un clip LTX-2 ya renderizado.
# Uso: python .\scripts\hoja_contacto.py --clip assets\videos\clip_01.mp4 --out assets\qc\clip_01_hoja.png
# - CWD debe ser la raíz del proyecto.
# - Usa ffmpeg (ya empaquetado) para extraer frames a 1 s de diferencia.
# - Guarda PNG con lista de timestamps y estado de la ficha (si hay).

import os, sys, argparse, math, subprocess, json
from pathlib import Path

RAIZ = Path(".").resolve()
sys.path.insert(0, str(RAIZ / "scripts"))

def main():
    p = argparse.ArgumentParser(description="Hoja de contacto QC para clips LTX-2")
    p.add_argument("--clip", required=True, help="Ruta al clip .mp4 ya renderizado (relativo a RAIZ)")
    p.add_argument("--out", required=True, help="Ruta PNG salida (relativa a RAIZ)")
    p.add_argument("--fps", type=int, default=1, help="Extraer 1 frame cada N segundos (default 1)")
    args = p.parse_args()

    clip = RAIZ / args.clip
    out = RAIZ / args.out
    out.parent.mkdir(parents=True, exist_ok=True)

    # Extraer frames cada N segundos
    cmd = [
        "ffmpeg", "-v", "quiet", "-select_streams", "v:0",
        "-metadata:s:v:0", "timecode=00:00:00.00",
        "-fs", "256K", "-vf", f"fps={1/args.fps}",
        "-frame_pts", "true", "-f", "image2pipe",
        "-vcodec", "png", "-"
    ]
    try:
        proc = subprocess.run(cmd + [str(clip)], capture_output=True, text=True, timeout=600)
        if proc.returncode != 0:
            print(f"ERROR ffmpeg: {proc.stderr[-200:]}"); return
    except subprocess.TimeoutExpired:
        print("TIMEOUT extracting frames"); return

    # Recolectar info: cuantos frames se obtuvieron + primeros y últimos timestamps
    # Usamos ffprobe para contar
    probe = subprocess.run(
        ["ffprobe", "-v", "quiet", "-select_streams", "v:0", "-count_frames", "-show_entries", "stream=nb_frames", "-of", "default", str(clip)],
        capture_output=True, text=True
    )
    n_frames = int(probe.stdout.split()[0]) if probe.stdout.strip() else 0

    # Generar grid simple (colapsado en una línea de texto con timestamps)
    # Re-leer frames con python para no depender de ffprobe de nuevo
    import PIL.Image
    import io
    frames_info = []
    # Llama simple: extraer 5 frames representativos (cada N s)
    step = max(1, int(args.fps))
    for t in range(0, max(1, n_frames // step + 1)):
        tt = t * step
        # ffmpeg -ss para salto temporal (rápido)
        tcmd = ["ffmpeg", "-v", "quiet", "-ss", str(tt), "-i", str(clip),
                "-vframes", "1", "-vf", f"scale=320:-1", "-f", "image2", "-"]
        try:
            res = subprocess.run(tcmd, capture_output=True, text=True, timeout=30)
            if res.returncode == 0 and res.stdout:
                img = PIL.Image.open(io.BytesIO(res.stdout))
                # calcular tiempo real (no exacto, muestra)
                ts = f"{tt:.1f}s"
                frames_info.append((ts, img))
        except Exception as e:
            frames_info.append((f"ERR {e}", None))

    # Build simple text log
    lines = []
    lines.append(f"Hoja contacto: {args.clip.name}")
    lines.append(f"Frames extraídos cada {step}s de {n_frames} totales")
    lines.append("-" * 50)
    for ts, img in frames_info:
        lines.append(f" [{ts}]  frame presente")
    lines.append("-" * 50)
    lines.append(f"Total frames generados: {len(frames_info)}")
    txt = "\n".join(lines)

    # Guardar como PNG una imagen horizontal con los thumbnails superpuestos (simple)
    # Creamos una imagen grande horizontal: cada thumbnail 120px ancho, 68px alto aprox
    thumb_w, thumb_h = 120, 68
    total_w = thumb_w * len(frames_info) + 20
    total_h = thumb_h + 40
    canvas = PIL.Image.new("RGB", (total_w, total_h), (20, 20, 30))
    draw = PIL.ImageDraw.Draw(canvas)
    # Título
    try:
        font_big = PIL.ImageFont.truetype("C:/Windows/Fonts/Arial.ttf", 14)
        font_small = PIL.ImageFont.truetype("C:/Windows/Fonts/Arial.ttf", 10)
    except:
        font_big = font_small = None
    if font_big:
        draw.text((20, 5), txt[:80], fill=(232, 179, 76), font=font_big)

    x = 10
    for ts, img in frames_info:
        if img:
            # resize manteniendo aspecto pero fijo alto thumb_h
            ratio = thumb_h / img.height
            rw = int(img.width * ratio)
            img = img.resize((rw, thumb_h), PIL.Image.LANCZOS)
            # pegar
            canvas.paste(img, (x, 25))
            # label debajo
            if font_small:
                draw.text((x, thumb_h + 22), ts[:8], fill=(180, 180, 180), font=font_small)
        x += thumb_w + 10

    canvas.save(out)
    print(f"✔ Hoja de contacto guardada en {out}")

if __name__ == "__main__":
    main()