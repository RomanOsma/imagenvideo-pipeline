# ==============================================================
#  revista_qc.py - Checklist visual de 8 puntos para un clip
#  LTX-2 tras la generacion (inspirada en review.md del repo
#  anime-con-ia, adaptada a video-novela).
#
#  Uso (CWD = raiz del proyecto):
#    py scripts/revista_qc.py --clip assets/clips/clip_01_e1_salida.mp4 ^
#       [--ficha assets/fichas/ficha_01.png]
#
#  Genera: grid QC de 5 frames + checklist ASCII en consola y en
#  un .txt junto al clip. La revision visual final la hace el
#  director o el agente Artista (LM Studio, con vision).
# ==============================================================

import argparse
import os
import sys

import imageio
from PIL import Image


def main():
    parser = argparse.ArgumentParser(description="Checklist visual QC para clip LTX-2")
    parser.add_argument("--clip", required=True, help="Clip .mp4 generado (relativo a la raiz)")
    parser.add_argument("--ficha", default="", help="Ficha de referencia del personaje .png (opcional)")
    args = parser.parse_args()

    clip = args.clip
    if not os.path.exists(clip):
        print(f"[ERROR] No existe el clip: {clip}")
        sys.exit(1)

    # 1. Contar frames y duracion con imageio (ffmpeg empaquetado)
    reader = imageio.get_reader(clip)
    meta = reader.get_meta_data()
    fps = meta.get("fps", 25) or 25
    n_frames = 0
    samples = []  # 5 frames representativos
    frames_tot = []
    for frame in reader:
        frames_tot.append(frame)
        n_frames += 1
    reader.close()

    dur = n_frames / fps if fps else 0

    # 5 samples equiespaciados para el grid QC
    idx = [int(n_frames * k / 5) for k in range(5)] if n_frames else []
    for i in idx:
        if 0 <= i < len(frames_tot):
            img = Image.fromarray(frames_tot[i])
            alto = 68
            ratio = alto / img.height
            ancho = max(1, int(img.width * ratio))
            samples.append((i / fps, img.resize((ancho, alto), Image.LANCZOS)))

    # Guardar grid QC junto al clip
    qc_grid = os.path.join(os.path.dirname(clip), os.path.basename(clip).rsplit(".", 1)[0] + "_qc_grid.png")
    if samples:
        total_w = sum(s.width for _, s in samples) + 10 * (len(samples) + 1)
        canvas = Image.new("RGB", (total_w, 68 + 22), (20, 20, 30))
        x = 10
        for ts, img in samples:
            canvas.paste(img, (x, 10))
            x += img.width + 10
        canvas.save(qc_grid)

    # 2. Checklist de 8 puntos (texto ASCII, sin emojis)
    lines = []
    lines.append(f"QC REVISTA: {os.path.basename(clip)}")
    lines.append(f"Duracion aproximada: {dur:.1f} s - {n_frames} frames @ {fps:.0f} fps")
    lines.append("")
    checks = [
        ("1. Orden de acciones", "¿La secuencia de movimientos sigue el orden del guion (sin golpes fundidos)?"),
        ("2. Contactos legibles", "¿Cada golpe/parada clave se lee claramente (sin blur, sin estar oculto)?"),
        ("3. Personajes activos", "¿Ningun personaje queda quieto esperando una accion?"),
        ("4. Contacto no escondido", "¿Ningun contacto clave queda escondido por un corte o movimiento de camara?"),
        ("5. Guardia inicial", "¿El primer frame muestra postura de preparacion/guardia?"),
        ("6. Reacciones al vector", "¿Las reacciones siguen la direccion de la accion (cabezas que vuelven, cuerpos que se alejan)?"),
        ("7. Cortes en los golpes", "¿Los cortes aterrizan sobre los golpes (sin cortes sueltos en medio de la accion)?"),
        ("8. Consistencia de personas", "¿Caras y cuerpos son los mismos de frame a frame (sin deriva de personaje)?"),
    ]
    for titulo, pregunta in checks:
        lines.append(f"[ ] {titulo}: {pregunta}")
    lines.append("")
    if args.ficha:
        if os.path.exists(args.ficha):
            lines.append(f"Ficha de referencia: {args.ficha}")
            lines.append("  - Comparar contra la ficha canonica v2 (sin drift de identidad)")
        else:
            lines.append(f"[AVISO] Ficha no encontrada: {args.ficha}")
    else:
        lines.append("(Sin ficha de referencia: comparar manualmente con assets/fichas/)")
    lines.append("")
    lines.append("VEREDICTO RAPIDO: pasar / arreglar una sola cosa / rehacer")
    lines.append(f"Grid QC generado: {qc_grid}")

    txt = "\n".join(lines)
    print(txt)

    out_txt = os.path.join(os.path.dirname(clip), os.path.basename(clip).rsplit(".", 1)[0] + "_qc.txt")
    with open(out_txt, "w", encoding="utf-8") as f:
        f.write(txt + "\n")
    print(f"[OK] Checklist guardado en {out_txt}")


if __name__ == "__main__":
    main()
