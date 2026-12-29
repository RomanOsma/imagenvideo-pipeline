# scripts/revista_qc.py
# Ejecuta la checklist visual de 8 puntos para un clip LTX-2 tras la generación.
# Uso: python .\scripts\revista_qc.py --clip assets\videos\clip_01.mp4 --ficha assets\fichas\ficha_01_rajar.png
# - CWD debe ser la raíz del proyecto.
# - Inspired por review.md de Higgsfield-fight-choreographer, adaptado para video-novela.

import argparse, subprocess, json
from pathlib import Path

RAIZ = Path(".").resolve()

def main():
    p = argparse.ArgumentParser(description="Checklist visual QC para clip LTX-2")
    p.add_argument("--clip", required=True, help="Clip .mp4 generado")
    p.add_argument("--ficha", required=True, help="Ficha de referencia del personaje .png")
    args = p.parse_args()

    clip = RAIZ / args.clip
    ficha = RAIZ / args.ficha

    # 1. Contar frames y duración
    probe = subprocess.run(
        ["ffprobe", "-v", "quiet", "-select_streams", "v:0", "-count_frames", "-show_entries", "stream=nb_frames", "-of", "default", str(clip)],
        capture_output=True, text=True
    )
    n_frames = int(probe.stdout.split()[0]) if probe.stdout.strip() else 0
    # Durada aproximada: LTX-2 suele ~30 fps
    dur = n_frames / 30 if n_frames else 0

    lines = []
    lines.append(f"📽️ QC REVISA: {clip.name}")
    lines.append(f"Duración aproximada: {dur:.1f} s · {n_frames} frames")
    lines.append("")

    # 2. Generar hoja de contacto rápida (usando el script anterior o un extractor simple)
    # Extraer 1 frame cada 0.5 s para la revisión visual
    qc_img = clip.with_name(clip.stem + "_qc_grid.png")
    # Quédate quieto: usamos ffmpeg para extraer 5 frames representativos
    cmd_ss = [
        "ffmpeg", "-v", "quiet", "-ss", "0", "-i", str(clip),
        "-vf", "fps=0.2,scale=320:-1", "-frames:v", "5", "-f", "image2pipe", "-vcodec", "png", "-"
    ]
    try:
        proc = subprocess.run(cmd_ss, capture_output=True, text=True, timeout=60)
        # No guardamos aquí, solo comprobamos que no falla
    except Exception as e:
        lines.append(f"⚠ No se pudieron extraer frames QC: {e}")

    # 3. Checklist visual (8 puntos, inspirados en review.md)
    checks = [
        ("1. Orden de acciones", "¿La secuencia de movimientos sigue el orden esperado (no merged hits)?"),
        ("2. Contactos legibles", "¿Cada golpe/plano clave se lee claramente (no blur, no oculto por cámara)?"),
        ("3. Personajes activos", "¿Ningún personaje está parado quieto esperando un golpe?"),
        ("4. Contacto no escondido", "¿Ningún contacto clave queda oculto accidentalmente por un corte o movimiento de cámara?"),
        ("5. Guardia inicial", "¿El primer frame muestra postura de guardia/preparación?"),
        ("6. Reacciones al vector", "¿Las reacciones siguen la dirección del golpe (cabeza que vuelve, cuerpo que va al muro)?"),
        ("7. Cortes en los golpes", "¿Los cortes aterrizan sobre los golpes (no cuts sueltos en medio de la acción)?"),
        ("8. Consistencia de personas", "¿Caras y cuerpos son los mismos de frame a frame (no deriva de personaje)?"),
    ]

    for i, (titulo, pregunta) in enumerate(checks, 1):
        lines.append(f"✅ {i}. {titulo}: {pregunta}")

    # 4. Verificar consistencia de la ficha si existe
    if ficha.exists():
        lines.append("")
        lines.append(f"📎 Ficha de referencia: {ficha.name}")
        lines.append("   - Comparar contra la ficha v2 canónica (no drift de identidad)")
        lines.append("   - Si la ficha es la v1 turnaround, anotar si coincide con la identidad esperada")
    else:
        lines.append("")
        lines.append(f"⚠️ Ficha no encontrada: {args.ficha}")

    # 5. Veredicto rápido
    lines.append("")
    lines.append("--- VEREDICTO RÁPIDO ---")
    lines.append("¿Pasa (✓), arreglar una sola cosa (↻) o rehacer (✗)? Escribe 'pass', 'retry' o 'redo'.")

    # Mostrar en consola (o podríamos escribir a un .txt)
    txt = "\n".join(lines)
    print(txt)

    # Opcional: guardar en un txt junto al clip
    #out_txt = clip.with_name(clip.stem + "_qc.txt")
    #out_txt.write_text(txt, encoding="utf-8")
    #lines.append(f"\n🗒️ Registro guardado en {out_txt.name}")

if __name__ == "__main__":
    main()