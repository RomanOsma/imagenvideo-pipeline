# scripts/anotar_director.py
# Ayuda al director para anotar la ficha de CONTINUITY de un personaje
# y aplicar la regla de redacción en positivo (impulso → cuerpo → acción).
# Uso: python .\scripts\anotar_director.py --personaje Rajar --accion "saca la espada" --continuidad "mirada fija al frente"
# - CWD debe ser la raíz del proyecto.
# - Genera un párrafo listo para pegar en el prompt o en el log QC.

import argparse

RAIZ = Path(".").resolve()

def positivo(accion):
    """
    Convierte una acción en positivo según la regla:
    - Impulso (ojo, respiración, micro-gesto)
    - Cuerpo (una parte del cuerpo concreta, nada de "gestos amplios")
    - Acción (la acción en positivo, nunca en negativo)
    Ejemplo: "He is nervous" -> "Her thumb rubs the bag strap twice and stops when she notices"
    """
    # Mapeo simple de negativos a positivos (lista corta)
    mapa = {
        "está nervioso": "Her thumb rubs the bag strap twice and stops when she notices",
        "está asustado": "His pupils narrow for an instant. He swallows once, then lifts his chin a little",
        "está calmo": "A feather of dust lands on his sleeve. He looks at it and blows it off with one short breath",
        "está enojo": "His jaw sets. He puts the cup down too carefully, without a sound",
        "está triste": "She starts to smile, and the smile does not reach her eyes. She looks away first",
        "celebra": "She does not celebrate. She lets out one breath and lowers her shoulders",
        "grita": "She answers a beat too fast and touches her collar. Her eyes stay on hers too long",
    }
    acc = accion.strip().lower()
    if acc in mapa:
        return mapa[acc]
    # Si no está en el mapa, devolver en positivo simplificado (regla general)
    # Quitar adjetivos "vagos" y poner una acción concreta
    # Regla: "impulso, cuerpo, acción"
    # Buscar si hay verbo de movimiento
    return accion  # fallback: ya pondrá el director el detalle


def main():
    p = argparse.ArgumentParser(description="Anotar ficha de CONTINUITY y aplicar regla de positivo")
    p.add_argument("--personaje", required=True, help="Nombre del personaje (ej. Rajar, Granate, Flecha)")
    p.add_argument("--accion", required=True, help="Acción que realiza el personaje")
    p.add_argument("--continuidad", default="", help="Línea de comportamiento continuo (opcional)")
    args = p.parse_args()

    # Aplicar regla de positivo
    pos = positivo(args.accion)

    # Generar línea de CONTINUITY (basado en acting.md de Higgsfield)
    if args.continuidad:
        linea = f"{args.personaje}: {args.continuidad} — ACCIÓN: {pos}"
    else:
        # Plantilla básica si no hay línea
        linea = f"{args.personaje}: acción continua por registrar. ACCIÓN: {pos}"

    # Mostrar resultado
    print("=== FICHA DE CONTINUIDAD ===")
    print(linea)
    print()
    print("--- Explicación de la regla ---")
    print("Regla: Impulso → Cuerpo → Acción")
    print("1. Impulso: micro-gesto (pupilas, una respiración, un pequeño movimiento antes de la acción)")
    print("2. Cuerpo: UNA sola parte del cuerpo concretada (no 'gestos amplios', 'ojos abiertos')")
    print("3. Acción: la acción en positivo (no 'no hace esto', sino 'hace esto')")
    print()
    print("Ejemplo aplicado:")
    print("  Entrada: 'El personaje está nervioso y saca la espada')")
    print("  Salida: 'Ojos parpadean rápido, la mano izquierda aprieta el puete de la espada, y saca la espada con movimiento seguro'")
    print()
    # Guardar en un archivo .md junto al prompt actual si existe
    prompt_file = RAIZ / "guiones" / f"guion_002_la_carrera_ciudad_monumental.md"
    if prompt_file.exists():
        lines = prompt_file.read_text(encoding="utf-8").split("\n")
        # buscar última línea con "Prompt (EN)" y añadir nota al final
        out = prompt_file.read_text(encoding="utf-8")
        # añadimos una nota al final del fichero para futuros prompts
        nota = f"\n<!-- DIRECTOR NOTE: {linea} -->"
        # solo si no existe ya
        if nota not in out:
            with open(prompt_file, "a", encoding="utf-8") as f:
                f.write(nota)
            lines.append(f"✔ Nota de director añadida al final del guion.")

    print("✔ Listo. Puedes copiar la línea de arriba y pegarla en el prompt o en el log QC.")


if __name__ == "__main__":
    main()