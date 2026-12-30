# ==============================================================
#  montar_episodio.py - Une los 6 clips de un episodio en UN SOLO
#  video MP4 (montaje E1->E6) usando el ffmpeg empaquetado de
#  imageio-ffmpeg (no requiere ffmpeg en el PATH).
#
#  Uso (CWD = raiz del proyecto):
#    py scripts/montar_episodio.py
#    py scripts/montar_episodio.py --toma tomaA
#    py scripts/montar_episodio.py --toma tomaB --out montages/episodio_002_tomaB.mp4
#    py scripts/montar_episodio.py --clips clip1.mp4,clip2.mp4,... --out montages/mejor.mp4
#
#  Tomas reconocidas:
#    tomaA (default): clip_01_e1_salida.mp4 ... clip_06_e6_victoria.mp4 (cadena)
#    tomaB/C/D/E:     clip_01_e1_salida_<toma>.mp4 ... clip_06_e6_victoria_<toma>.mp4
#
#  Salida por defecto: montages/episodio_002_<toma>.mp4
#  Nota: concatena por re-encode (libx264) para evitar problemas de
#  timestamps entre clips; calidad CRF 18, preset slow.
# ==============================================================
import argparse
import os
import subprocess
import sys
import tempfile

import imageio_ffmpeg


TOMAS = {
    "tomaA": [
        "assets/clips/clip_01_e1_salida.mp4",
        "assets/clips/clip_02_e2_calculo.mp4",
        "assets/clips/clip_03_e3_arranque.mp4",
        "assets/clips/clip_04_e4_atajo.mp4",
        "assets/clips/clip_05_e5_climax.mp4",
        "assets/clips/clip_06_e6_victoria.mp4",
    ],
}


def clips_para_toma(toma):
    if toma in TOMAS:
        return TOMAS[toma]
    # tomaB/C/D/E: mismo patron de nombres que noche_autonoma.ps1
    suf = toma  # p.ej. "tomaB"
    etiquetas = ["e1_salida", "e2_calculo", "e3_arranque", "e4_atajo", "e5_climax", "e6_victoria"]
    return [f"assets/clips/clip_{i+1:02d}_{et}_{suf}.mp4" for i, et in enumerate(etiquetas)]


def main():
    parser = argparse.ArgumentParser(description="Monta los 6 clips en un solo video")
    parser.add_argument("--toma", default="tomaA", help="tomaA (default), tomaB, tomaC, tomaD, tomaE, tomaF")
    parser.add_argument("--clips", default=None, help="Lista de clips separados por coma para montaje 'mejor toma'")
    parser.add_argument("--out", default=None, help="Ruta de salida .mp4")
    args = parser.parse_args()

    toma = args.toma
    if args.clips:
        clips = [c.strip().replace("/", "\\") for c in args.clips.split(",") if c.strip()]
        etiqueta = "mejor"
    else:
        clips = clips_para_toma(toma)
        etiqueta = toma
    out = args.out or f"montages/episodio_002_{etiqueta}.mp4"

    # Validar clips
    faltan = [c for c in clips if not os.path.exists(c)]
    if faltan:
        print("[ERROR] Faltan clips para montar:")
        for f in faltan:
            print(f"  - {f}")
        print("Genera los clips primero o indica otra --toma.")
        sys.exit(1)

    ffmpeg = imageio_ffmpeg.get_ffmpeg_exe()
    os.makedirs(os.path.dirname(os.path.abspath(out)) or ".", exist_ok=True)

    # Lista de concat para ffmpeg (rutas absolutas, escaped)
    raiz = os.getcwd()
    lista_path = os.path.join(tempfile.gettempdir(), "concat_episodio_002.txt")
    with open(lista_path, "w", encoding="ascii") as f:
        for c in clips:
            abs_c = os.path.abspath(os.path.join(raiz, c)).replace("\\", "/")
            f.write(f"file '{abs_c}'\n")

    print(f"Montando {len(clips)} clips ({toma}) -> {out}")
    for c in clips:
        mb = os.path.getsize(c) / (1024 * 1024)
        print(f"  + {c} ({mb:.2f} MB)")

    cmd = [
        ffmpeg, "-y",
        "-f", "concat", "-safe", "0", "-i", lista_path,
        "-c:v", "libx264", "-crf", "18", "-preset", "slow",
        "-pix_fmt", "yuv420p",
        "-an",
        "-movflags", "+faststart",
        out,
    ]
    print("[1/2] Re-encode y concatenacion (esto puede tardar unos minutos)...")
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        print("[ERROR] ffmpeg fallo:")
        # mostrar solo las ultimas lineas utiles
        err = (r.stderr or "").strip().splitlines()
        for line in err[-20:]:
            print("  " + line)
        sys.exit(r.returncode)

    mb = os.path.getsize(out) / (1024 * 1024)
    print(f"[2/2] [OK] Video unificado guardado en: {out} ({mb:.2f} MB)")
    print("Siguiente paso (montaje con voz): anadir la voz de Boreal (Piper TTS)")
    print("  hook: 'esta noche, bajo las estrellas' (guion 002, escena E6).")
    print("  Ver produccion/diseno_cadena_clips_002.md y guion 002.")


if __name__ == "__main__":
    main()
