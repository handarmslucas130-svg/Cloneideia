"""Renderiza um quadro do jogo (1280x720) a partir dos assets e das posicoes do HUD.

Uso: python3 tools/render_frame.py [saida.png]
"""
import sys
import random
from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parents[1]
SAIDA = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("/tmp/render_frame.png")
LARG, ALT = 1280, 720
ESCALA_ARVORE = 0.18


def carregar(rel):
    return Image.open(RAIZ / rel).convert("RGBA")


def colar(canvas, img, x, y, w=None, h=None):
    if w is not None and h is not None:
        img = img.resize((w, h), Image.LANCZOS)
    canvas.alpha_composite(img, (int(x), int(y)))


def suavizar_bordas(img, faixa=24):
    img = img.copy()
    pixels = img.load()
    largura, altura = img.size
    for y in range(altura):
        for x in range(largura):
            distancia = min(x, y, largura - 1 - x, altura - 1 - y)
            fator = min(1.0, distancia / faixa)
            r, g, b, alpha = pixels[x, y]
            pixels[x, y] = (r, g, b, round(alpha * fator))
    return img


def main():
    canvas = Image.new("RGBA", (LARG, ALT), (82, 127, 53, 255))

    # Manchas de vegetação sobre uma base contínua, como nos chunks do mundo.
    rng = random.Random(42)
    gramas = [
        "assets/tilesets/terreno/grama.png",
        "assets/tilesets/terreno/grama_com_folhas.png",
        "assets/tilesets/terreno/grama_florida.png",
    ]
    for _ in range(12):
        patch = carregar(rng.choice(gramas))
        patch = patch.crop((12, 12, patch.width - 12, patch.height - 12))
        patch = suavizar_bordas(patch)
        escala = rng.uniform(0.75, 1.1)
        patch = patch.resize(
            (round(patch.width * escala), round(patch.height * escala)),
            Image.LANCZOS,
        )
        x = rng.randint(-80, LARG)
        y = rng.randint(-80, ALT)
        canvas.alpha_composite(patch, (x, y))

    # Arvores (7x4), conforme scripts/environment/mundo.gd.
    texturas_arvores = [
        "assets/environment/trees/arvores_1/arvore_amarela.png",
        "assets/environment/trees/arvores_1/carvalho_frondoso.png",
        "assets/environment/trees/arvores_1/pinheiro_alto.png",
        "assets/environment/trees/arvores_2/carvalho.png",
        "assets/environment/trees/arvores_2/macieira.png",
        "assets/environment/trees/arvores_2/pinheiro.png",
        "assets/environment/trees/arvores_3/abeto.png",
        "assets/environment/trees/arvores_3/cerejeira_em_flor.png",
        "assets/environment/trees/arvores_3/salgueiro_chorao.png",
    ]
    cols, rows = 7, 4
    mx, my = 110.0, 90.0
    passo_x = (LARG - 2 * mx) / (cols - 1)
    passo_y = (ALT - 2 * my) / (rows - 1)
    i = 0
    for r in range(rows):
        for c in range(cols):
            pos_x = mx + c * passo_x
            pos_y = my + r * passo_y
            tex = carregar(texturas_arvores[i % len(texturas_arvores)])
            tw, th = tex.size
            scaled_w = max(1, round(tw * ESCALA_ARVORE))
            scaled_h = max(1, round(th * ESCALA_ARVORE))
            tex = tex.resize((scaled_w, scaled_h), Image.LANCZOS)
            colar(canvas, tex, pos_x - scaled_w / 2, pos_y - scaled_h)
            i += 1

    # HUD (posicoes logicas 1280x720).
    colar(canvas, carregar("assets/UI/hud/carta_jogador.png"), 19, 4, 567, 166)
    colar(canvas, carregar("assets/UI/hud/botao_loja.png"), 888, 24, 254, 91)
    colar(canvas, carregar("assets/UI/hud/botao_config.png"), 1152, 24, 104, 97)
    colar(canvas, carregar("assets/UI/hud/avatar_base.png"), 15, 512, 175, 187)
    colar(canvas, carregar("assets/UI/hud/barra_xp_fundo.png"), 157, 605, 1105, 69)

    # Preenchimento de XP (exemplo: 35%).
    verde = carregar("assets/UI/hud/barra_xp_verde.png")
    trilho_x, trilho_y, trilho_w, trilho_h = 144, 28, 1270, 36
    esc_x = 1105 / 1443
    esc_y = 69 / 90
    faixa = 0.35
    vw = int(trilho_w * esc_x * faixa)
    vh = int(trilho_h * esc_y)
    vx = 157 + int(trilho_x * esc_x)
    vy = 605 + int(trilho_y * esc_y)
    verde_r = verde.resize((int(trilho_w * esc_x), int(trilho_h * esc_y)), Image.LANCZOS)
    verde_r = verde_r.crop((0, 0, vw, vh))
    canvas.alpha_composite(verde_r, (vx, vy))

    canvas.convert("RGB").save(SAIDA)
    print("renderizado:", SAIDA, canvas.size)


if __name__ == "__main__":
    main()
