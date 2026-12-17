"""Extrai os elementos do HUD da imagem de referência (fundo quadriculado) para PNGs com transparência.

Entrada: foto da segunda tela na raiz do projeto.
Saída: assets/UI/hud/*.png (todas em 1672x940 de referência, recortadas).

Uso: python3 tools/asset_import/extrair_hud.py [caminho_da_foto]
"""
import sys
from collections import deque
from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
FOTO = Path(sys.argv[1]) if len(sys.argv) > 1 else RAIZ / "ec33a921-cf22-481e-ba4e-12e5505e0a2a.jpg"
SAIDA = RAIZ / "assets" / "UI" / "hud"
SAIDA.mkdir(parents=True, exist_ok=True)

# Limites do fundo quadriculado (cinza claro / branco, sem cor).
LIMIAR_CLARO = 195
SATURACAO_MAX = 32


def eh_fundo(r, g, b):
    return min(r, g, b) > LIMIAR_CLARO and (max(r, g, b) - min(r, g, b)) < SATURACAO_MAX


def remover_fundo(im):
    """Deixa transparente o fundo quadriculado ligado às bordas (preenchimento por inundação).

    O texto e os ícones claros ficam preservados, pois estão cercados por pixels escuros.
    """
    im = im.convert("RGB")
    w, h = im.size
    px = im.load()
    fundo = [[False] * w for _ in range(h)]
    fila = deque()
    for x in range(w):
        for y in (0, h - 1):
            if eh_fundo(*px[x, y]) and not fundo[y][x]:
                fundo[y][x] = True
                fila.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            if eh_fundo(*px[x, y]) and not fundo[y][x]:
                fundo[y][x] = True
                fila.append((x, y))
    while fila:
        x, y = fila.popleft()
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < w and 0 <= ny < h and not fundo[ny][nx] and eh_fundo(*px[nx, ny]):
                fundo[ny][nx] = True
                fila.append((nx, ny))
    rgba = im.convert("RGBA")
    out = rgba.load()
    for y in range(h):
        for x in range(w):
            if fundo[y][x]:
                r, g, b, _ = out[x, y]
                out[x, y] = (r, g, b, 0)
    return rgba


def preencher_por_patch(im, dest, src):
    """Copia (em mosaico) um pedaço limpo da textura para cobrir um texto gravado na imagem."""
    px = im.load()
    dx0, dy0, dx1, dy1 = dest
    sx0, sy0, sx1, sy1 = src
    sw, sh = sx1 - sx0, sy1 - sy0
    for y in range(dy0, dy1):
        for x in range(dx0, dx1):
            px[x, y] = px[sx0 + (x - dx0) % sw, sy0 + (y - dy0) % sh]


def main():
    original = Image.open(FOTO).convert("RGB")
    print("foto:", FOTO.name, original.size)

    # --- Cartão do jogador (topo esquerdo): avatar + placa de nome + selo de nível ---
    carta = original.crop((25, 5, 765, 222))
    preencher_por_patch(carta, (221, 66, 462, 108), (463, 60, 510, 110))   # apaga "Aldric Valen"
    preencher_por_patch(carta, (543, 70, 662, 106), (661, 71, 675, 103))   # apaga "NÍVEL 1"
    remover_fundo(carta).save(SAIDA / "carta_jogador.png")

    # --- Botão LOJA (topo direito) ---
    loja = original.crop((1160, 32, 1492, 150))
    remover_fundo(loja).save(SAIDA / "botao_loja.png")

    # --- Botão de configurações (engrenagem) ---
    config = original.crop((1505, 32, 1640, 158))
    remover_fundo(config).save(SAIDA / "botao_config.png")

    # --- Avatar inferior esquerdo ---
    avatar = original.crop((20, 668, 248, 912))
    remover_fundo(avatar).save(SAIDA / "avatar_base.png")

    # --- Barra de XP sem preenchimento (trilho escuro no lugar do verde) ---
    barra = original.crop((205, 790, 1648, 880)).convert("RGB")
    bpx = barra.load()
    # Região verde na barra recortada: x 349-205=144 até 1417-205=1212; y 818-790=28 até 854-790=64.
    trilho_x0, trilho_x1 = 140, 1220
    trilho_y0, trilho_y1 = 25, 67
    # Tira limpa e uniforme do trilho vazio (original x 1480..1560 -> recorte 1275..1355), mesmo y.
    fonte_x0 = 1275
    fonte_w = 80
    for y in range(trilho_y0, trilho_y1):
        for x in range(trilho_x0, trilho_x1):
            bpx[x, y] = bpx[fonte_x0 + (x - trilho_x0) % fonte_w, y]
    remover_fundo(barra).save(SAIDA / "barra_xp_fundo.png")

    # --- Preenchimento verde da barra (esticado até a largura do trilho no jogo) ---
    verde = original.crop((349, 818, 1417, 854))
    verde.save(SAIDA / "barra_xp_verde.png")

    for arq in sorted(SAIDA.glob("*.png")):
        im = Image.open(arq)
        print("gerado:", arq.relative_to(RAIZ), im.size, im.mode)


if __name__ == "__main__":
    main()
