"""Analise pixel a pixel de um quadro renderizado do jogo.

Uso: python3 tools/analise_pixels.py [frame.png]
"""
import sys
from pathlib import Path

from PIL import Image

ARQUIVO = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("/tmp/render_frame.png")


def contar_nao_fundo(img, x0, y0, x1, y1, fundo=(10, 14, 18)):
    n = 0
    for y in range(max(0, y0), min(img.height, y1)):
        for x in range(max(0, x0), min(img.width, x1)):
            r, g, b = img.getpixel((x, y))[:3]
            if not (abs(r - fundo[0]) < 12 and abs(g - fundo[1]) < 12 and abs(b - fundo[2]) < 12):
                n += 1
    return n


def main():
    img = Image.open(ARQUIVO).convert("RGB")
    print("quadro:", img.size, "pixels totais:", img.width * img.height)

    regioes = {
        "cartao_jogador": (19, 4, 586, 170),
        "botao_loja": (888, 24, 1142, 115),
        "botao_config": (1152, 24, 1256, 121),
        "avatar_base": (15, 512, 190, 699),
        "barra_xp": (157, 605, 1262, 674),
    }
    print("\nRegioes do HUD (pixels nao-fundo):")
    for nome, (x0, y0, x1, y1) in regioes.items():
        area = (x1 - x0) * (y1 - y0)
        n = contar_nao_fundo(img, x0, y0, x1, y1)
        pct = 100.0 * n / area if area else 0
        print(f"  {nome:18s}: {n:6d}/{area:6d} ({pct:5.1f}%)")

    # Arvores.
    LARG, ALT = img.size
    cols, rows = 7, 4
    mx, my = 110.0, 90.0
    passo_x = (LARG - 2 * mx) / (cols - 1)
    passo_y = (ALT - 2 * my) / (rows - 1)
    print("\nArvores (pixels nao-fundo em 60x60 ao redor do tronco):")
    total_arvores = 0
    for r in range(rows):
        for c in range(cols):
            cx = int(mx + c * passo_x)
            cy = int(my + r * passo_y)
            n = contar_nao_fundo(img, cx - 30, cy - 60, cx + 30, cy + 30)
            total_arvores += n
            if n < 50:
                print(f"  arvore ({c},{r}) em ({cx},{cy}): POUCOS pixels ({n})")
    print(f"  total pixels de arvore: {total_arvores}")

    # Verificacao de sanidade.
    print("\nChecagens:")
    ok = True
    for nome, (x0, y0, x1, y1) in regioes.items():
        area = (x1 - x0) * (y1 - y0)
        n = contar_nao_fundo(img, x0, y0, x1, y1)
        if n < area * 0.05:
            print(f"  FALHA: {nome} quase vazio ({n} pixels)")
            ok = False
    if total_arvores < 28 * 50:
        print("  FALHA: arvores com pouco conteudo")
        ok = False
    if ok:
        print("  OK: todas as regioes tem conteudo esperado.")


if __name__ == "__main__":
    main()
