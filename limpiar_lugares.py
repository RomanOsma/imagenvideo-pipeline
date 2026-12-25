# limpiar_lugares.py
# Recorta las barras negras y la UI de Google Street View de las fotos de
# localizacion, y las redimensiona a un tamano amigable para SDXL img2img.
# Uso:  py limpiar_lugares.py <entrada.png> <salida.png> [ancho] [alto]
# Por defecto produce 1024x576 (16:9), un formato que SDXL procesa bien.

import sys
import os
from PIL import Image


def limpiar(ruta_entrada, ruta_salida, ancho=1024, alto=576):
    img = Image.open(ruta_entrada).convert("RGB")
    w, h = img.size

    # Margenes: barras negras laterales + UI de Street View (logo/botones/texto)
    margen_x = int(w * 0.04)        # 4% por lado
    margen_y_top = int(h * 0.02)    # 2% arriba
    margen_y_bot = int(h * 0.09)    # 9% abajo (logo Google + botones zoom + senal)

    img = img.crop((margen_x, margen_y_top, w - margen_x, h - margen_y_bot))

    # Recortar al centro con aspect 16:9 para no deformar la escena
    w2, h2 = img.size
    objetivo = ancho / alto  # 16:9 = 1.778
    if w2 / h2 > objetivo:
        nuevo_w = int(h2 * objetivo)
        x0 = (w2 - nuevo_w) // 2
        img = img.crop((x0, 0, x0 + nuevo_w, h2))
    else:
        nuevo_h = int(w2 / objetivo)
        y0 = (h2 - nuevo_h) // 2
        img = img.crop((0, y0, w2, y0 + nuevo_h))

    img = img.resize((ancho, alto), Image.LANCZOS)
    os.makedirs(os.path.dirname(os.path.abspath(ruta_salida)), exist_ok=True)
    img.save(ruta_salida)
    print(f"[OK] {os.path.basename(ruta_entrada)} -> {ruta_salida} ({ancho}x{alto})")


if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Uso: py limpiar_lugares.py <entrada.png> <salida.png> [ancho] [alto]")
        sys.exit(1)
    entrada = sys.argv[1]
    salida = sys.argv[2]
    ancho = int(sys.argv[3]) if len(sys.argv) > 3 else 1024
    alto = int(sys.argv[4]) if len(sys.argv) > 4 else 576
    limpiar(entrada, salida, ancho, alto)