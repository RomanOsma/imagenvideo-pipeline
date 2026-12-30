# ==============================================================
#  anotar_director.py - Ayuda al director a anotar la ficha de
#  CONTINUITY y aplicar la regla de redaccion en positivo
#  (impulso -> cuerpo -> accion, segun acting.md).
#
#  Uso (CWD = raiz del proyecto):
#    py scripts/anotar_director.py --personaje Rajar ^
#       --accion "saca la espada" --continuidad "mirada fija al frente"
#
#  NO modifica el guion aprobado; guarda la nota en
#  assets/qc/notas_director.md. Salida de consola 100% ASCII.
# ==============================================================
import argparse
from pathlib import Path

RAIZ = Path(".").resolve()
NOTAS = RAIZ / "assets" / "qc" / "notas_director.md"


def positivo(accion):
    mapa = {
        "esta nervioso": "Her thumb rubs the bag strap twice and stops when she notices",
        "esta asustado": "His pupils narrow for an instant. He swallows once, then lifts his chin a little",
        "esta calmo": "A feather of dust lands on his sleeve. He looks at it and blows it off with one short breath",
        "esta enojo": "His jaw sets. He puts the cup down too carefully, without a sound",
        "esta triste": "She starts to smile, and the smile does not reach her eyes. She looks away first",
        "celebra": "She lets out one breath and lowers her shoulders",
        "grita": "She answers a beat too fast and touches her collar. Her eyes stay on hers too long",
    }
    acc = accion.strip().lower()
    return mapa.get(acc, accion)


def main():
    p = argparse.ArgumentParser(description="Anotar ficha de CONTINUITY y aplicar regla de positivo")
    p.add_argument("--personaje", required=True, help="Nombre del personaje (ej. Rajar, Granate, Flecha)")
    p.add_argument("--accion", required=True, help="Accion que realiza el personaje")
    p.add_argument("--continuidad", default="", help="Linea de comportamiento continuo (opcional)")
    args = p.parse_args()

    pos = positivo(args.accion)
    if args.continuidad:
        linea = f"{args.personaje}: {args.continuidad} -- ACCION: {pos}"
    else:
        linea = f"{args.personaje}: accion continua por registrar. ACCION: {pos}"

    print("=== FICHA DE CONTINUIDAD ===")
    print(linea)
    print()
    print("--- Explicacion de la regla ---")
    print("Regla: Impulso -> Cuerpo -> Accion")
    print("1. Impulso: micro-gesto (pupilas, una respiracion, un pequeno movimiento antes de la accion)")
    print("2. Cuerpo: UNA sola parte del cuerpo concretada (no 'gestos amplios')")
    print("3. Accion: la accion en positivo (no 'no hace esto', sino 'hace esto')")
    print()
    print("Ejemplo aplicado:")
    print("  Entrada: 'El personaje esta nervioso y saca la espada'")
    print("  Salida: 'Ojos parpadean rapido, la mano izquierda aprieta el mango de la espada, y saca la espada'")

    NOTAS.parent.mkdir(parents=True, exist_ok=True)
    if not NOTAS.exists():
        NOTAS.write_text("# Notas de direccion del director\n", encoding="utf-8")
    with open(NOTAS, "a", encoding="utf-8") as f:
        f.write(f"\n- {linea}\n")
    print(f"\n[OK] Nota guardada en {NOTAS.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
