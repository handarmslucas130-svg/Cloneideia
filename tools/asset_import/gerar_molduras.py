#!/usr/bin/env python3
"""Gera as 4 molduras de raridade para as fotos dos personagens.

Raridades: raro, épico, lendário e mítico. Cada moldura tem 1024x1536 (mesmo
tamanho das fotos) e o centro transparente, para ficar por cima da foto.
Também gera as prévias em documentation/systems/molduras.

Uso: python3 tools/gerar_molduras.py
Requer Pillow: python3 -m pip install --user --break-system-packages pillow
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

RAIZ = Path(__file__).resolve().parent.parent.parent
SAIDA = RAIZ / "assets" / "UI" / "molduras"
PREVIA = RAIZ / "documentation" / "systems" / "molduras"
FOTOS = RAIZ / "assets" / "characters"

L, A = 1024, 1536
S = 2  # supersampling para bordas suaves

RARIDADES = {
    "raro": {
        "borda": 44,
        "raio_ext": 34,
        "raio_int": 16,
        "gradiente": [(0.0, (228, 234, 242)), (0.35, (150, 162, 178)), (0.6, (208, 216, 228)), (1.0, (108, 120, 136))],
        "externa": (56, 64, 76, 255),
        "interna": (242, 246, 252, 255),
        "luz": (255, 255, 255, 170),
        "sombra": (20, 24, 30, 170),
        "gema": ((111, 177, 224, 255), (196, 228, 252, 255), (38, 86, 136, 255)),
        "brilho": None,
    },
    "epico": {
        "borda": 56,
        "raio_ext": 40,
        "raio_int": 18,
        "gradiente": [(0.0, (255, 234, 166)), (0.3, (196, 142, 52)), (0.55, (255, 216, 124)), (0.8, (160, 108, 34)), (1.0, (238, 192, 98))],
        "externa": (74, 46, 12, 255),
        "interna": (255, 242, 200, 255),
        "luz": (255, 250, 222, 190),
        "sombra": (60, 36, 8, 180),
        "gema": ((155, 93, 229, 255), (218, 184, 255, 255), (68, 28, 118, 255)),
        "brilho": ((155, 93, 229, 70), 14),
    },
    "lendario": {
        "borda": 66,
        "raio_ext": 46,
        "raio_int": 20,
        "gradiente": [(0.0, (255, 238, 176)), (0.25, (214, 150, 40)), (0.5, (255, 212, 112)), (0.75, (180, 112, 20)), (1.0, (255, 228, 144))],
        "externa": (70, 38, 6, 255),
        "interna": (255, 246, 206, 255),
        "luz": (255, 252, 228, 210),
        "sombra": (70, 38, 6, 190),
        "gema": ((230, 57, 70, 255), (255, 172, 152, 255), (110, 14, 24, 255)),
        "brilho": ((255, 150, 40, 110), 18),
    },
    "mitico": {
        "borda": 76,
        "raio_ext": 52,
        "raio_int": 22,
        "gradiente": [(0.0, (120, 240, 255)), (0.25, (110, 140, 255)), (0.5, (190, 110, 255)), (0.75, (255, 120, 220)), (1.0, (120, 240, 255))],
        "externa": (24, 20, 70, 255),
        "interna": (236, 250, 255, 255),
        "luz": (255, 255, 255, 220),
        "sombra": (20, 16, 60, 200),
        "gema": ((140, 240, 255, 255), (236, 255, 255, 255), (40, 60, 160, 255)),
        "brilho": ((120, 180, 255, 130), 22),
    },
}


def P(x, y):
    return (int(round(x * S)), int(round(y * S)))


def R(x0, y0, x1, y1):
    return (int(round(x0 * S)), int(round(y0 * S)), int(round(x1 * S)), int(round(y1 * S)))


def E(pontos):
    return [P(x, y) for x, y in pontos]


def gradiente(tamanho, paradas):
    w, h = tamanho
    gw = gh = 192
    g = Image.new("RGB", (gw, gh))
    px = g.load()
    for y in range(gh):
        for x in range(gw):
            t = (x / (gw - 1) + y / (gh - 1)) / 2.0
            cor = paradas[-1][1]
            for i in range(len(paradas) - 1):
                p0, c0 = paradas[i]
                p1, c1 = paradas[i + 1]
                if t <= p1:
                    u = 0.0 if p1 == p0 else max(0.0, min(1.0, (t - p0) / (p1 - p0)))
                    cor = tuple(int(round(c0[k] + (c1[k] - c0[k]) * u)) for k in range(3))
                    break
            px[x, y] = cor
    return g.resize((w, h), Image.BICUBIC)


def mascara_anel(tamanho, raio_ext, borda, raio_int):
    w, h = tamanho
    m = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(m)
    d.rounded_rectangle((0, 0, w - 1, h - 1), radius=raio_ext, fill=255)
    d.rounded_rectangle((borda, borda, w - 1 - borda, h - 1 - borda), radius=raio_int, fill=0)
    return m


def gema_losango(d, cx, cy, r, cores):
    base, claro, escuro = cores
    pts = [P(cx, cy - r), P(cx + r * 0.78, cy), P(cx, cy + r), P(cx - r * 0.78, cy)]
    d.polygon(pts, fill=base)
    d.polygon([P(cx, cy - r), P(cx + r * 0.78, cy), P(cx, cy)], fill=claro)
    d.line(pts + [pts[0]], fill=escuro, width=max(2, int(r * 0.14 * S)), joint="curve")
    d.ellipse(R(cx - r * 0.34, cy - r * 0.46, cx - r * 0.06, cy - r * 0.18), fill=(255, 255, 255, 235))


def gema_redonda(d, cx, cy, r, cores):
    base, claro, escuro = cores
    d.ellipse(R(cx - r, cy - r, cx + r, cy + r), fill=base, outline=escuro, width=max(2, int(r * 0.16 * S)))
    d.ellipse(R(cx - r * 0.66, cy - r * 0.66, cx + r * 0.12, cy + r * 0.12), fill=claro)
    d.ellipse(R(cx - r * 0.46, cy - r * 0.52, cx - r * 0.16, cy - r * 0.22), fill=(255, 255, 255, 240))


def estrela(d, cx, cy, r, cor):
    pts = []
    for i in range(8):
        ang = i * math.pi / 4
        raio = r if i % 2 == 0 else r * 0.28
        pts.append(P(cx + math.cos(ang) * raio, cy + math.sin(ang) * raio))
    d.polygon(pts, fill=cor)


def ornamento_canto(rar, cfg):
    C = 280
    img = Image.new("RGBA", (C * S, C * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    b = cfg["borda"]
    gema = cfg["gema"]
    if rar == "raro":
        d.line(E([(b + 30, 8), (b + 30, b + 30), (8, b + 30)]), fill=cfg["luz"], width=2 * S, joint="curve")
        gema_losango(d, b * 0.55, b * 0.55, 14, gema)
        d.ellipse(R(b + 22, b + 22, b + 38, b + 38), fill=cfg["luz"])
    elif rar == "epico":
        placa = [(0, 0), (130, 0), (130, 20), (58, 58), (20, 130), (0, 130)]
        d.polygon(E(placa), fill=(112, 74, 22, 255))
        d.line(E([(130, 20), (58, 58), (20, 130)]), fill=cfg["interna"], width=3 * S, joint="curve")
        d.line(E([(0, 130), (20, 130), (58, 58), (130, 20), (130, 0)]), fill=cfg["externa"], width=2 * S, joint="curve")
        gema_losango(d, 54, 54, 24, gema)
        gema_losango(d, 100, 28, 9, gema)
        gema_losango(d, 28, 100, 9, gema)
    elif rar == "lendario":
        placa = [(0, 0), (190, 0), (190, 24), (80, 80), (24, 190), (0, 190)]
        d.polygon(E(placa), fill=(104, 62, 10, 255))
        d.line(E([(190, 24), (80, 80), (24, 190)]), fill=cfg["interna"], width=4 * S, joint="curve")
        d.line(E([(190, 24), (80, 80), (24, 190)]), fill=cfg["externa"], width=1 * S, joint="curve")
        for cx, cy in ((150, 40), (40, 150)):
            d.ellipse(R(cx - 15, cy - 15, cx + 15, cy + 15), outline=cfg["interna"], width=3 * S)
            d.ellipse(R(cx - 5, cy - 5, cx + 5, cy + 5), fill=cfg["gema"][0])
        gema_redonda(d, 66, 66, 30, gema)
        gema_losango(d, 118, 34, 10, gema)
        gema_losango(d, 34, 118, 10, gema)
        d.polygon(E([(190, 24), (236, 6), (214, 34), (196, 44)]), fill=cfg["interna"])
        d.polygon(E([(24, 190), (6, 236), (34, 214), (44, 196)]), fill=cfg["interna"])
    else:
        placa = [(0, 0), (230, 0), (230, 28), (98, 98), (28, 230), (0, 230)]
        d.polygon(E(placa), fill=(26, 22, 78, 255))
        d.line(E([(230, 28), (98, 98), (28, 230)]), fill=(150, 240, 255, 255), width=4 * S, joint="curve")
        d.line(E([(230, 16), (90, 90), (16, 230)]), fill=(200, 140, 255, 255), width=2 * S, joint="curve")
        d.polygon(E([(120, 12), (268, 0), (250, 20), (132, 30)]), fill=(140, 225, 255, 255))
        d.polygon(E([(132, 30), (262, 26), (236, 42), (140, 46)]), fill=(180, 150, 255, 255))
        d.polygon(E([(12, 120), (0, 268), (20, 250), (30, 132)]), fill=(140, 225, 255, 255))
        d.polygon(E([(30, 132), (26, 262), (42, 236), (46, 140)]), fill=(180, 150, 255, 255))
        gema_redonda(d, 74, 74, 36, gema)
        d.ellipse(R(74 - 22, 74 - 22, 74 + 22, 74 + 22), outline=(255, 255, 255, 200), width=2 * S)
        estrela(d, 196, 52, 16, (255, 255, 255, 235))
        estrela(d, 52, 196, 14, (255, 255, 255, 235))
        estrela(d, 150, 150, 10, (190, 245, 255, 235))
    return img


def ornamento_topo(rar, cfg):
    Wc, Hc = 420, 190
    img = Image.new("RGBA", (Wc * S, Hc * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx = 210
    gema = cfg["gema"]
    if rar == "raro":
        gema_losango(d, cx, 22, 13, gema)
    elif rar == "epico":
        escudo = [(cx - 48, 6), (cx + 48, 6), (cx + 48, 54), (cx, 96), (cx - 48, 54)]
        d.polygon(E(escudo), fill=(112, 74, 22, 255))
        d.line(E(escudo + [escudo[0]]), fill=cfg["interna"], width=3 * S, joint="curve")
        gema_redonda(d, cx, 46, 18, gema)
    elif rar == "lendario":
        d.polygon(E([(cx - 66, 44), (cx - 140, 16), (cx - 124, 44), (cx - 70, 62)]), fill=(255, 226, 140, 255))
        d.polygon(E([(cx + 66, 44), (cx + 140, 16), (cx + 124, 44), (cx + 70, 62)]), fill=(255, 226, 140, 255))
        d.rectangle(R(cx - 66, 30, cx + 66, 66), fill=(150, 96, 18, 255), outline=cfg["externa"], width=2 * S)
        for pts in (
            [(cx - 66, 30), (cx - 52, 4), (cx - 34, 30)],
            [(cx - 22, 30), (cx, 0), (cx + 22, 30)],
            [(cx + 34, 30), (cx + 52, 4), (cx + 66, 30)],
        ):
            d.polygon(E(pts), fill=(255, 220, 120, 255), outline=cfg["externa"])
        gema_redonda(d, cx, 48, 19, gema)
        gema_losango(d, cx - 44, 48, 9, gema)
        gema_losango(d, cx + 44, 48, 9, gema)
    else:
        for i, ang in enumerate(range(-160, -19, 20)):
            a = math.radians(ang)
            r0, r1 = 36, 86 if i % 2 == 0 else 68
            x0, y0 = cx + math.cos(a) * r0, 88 + math.sin(a) * r0
            x1, y1 = cx + math.cos(a) * r1, 88 + math.sin(a) * r1
            cor = (150, 240, 255, 255) if i % 2 == 0 else (200, 150, 255, 255)
            d.line([P(x0, y0), P(x1, y1)], fill=cor, width=5 * S)
        d.polygon(E([(cx - 40, 88), (cx - 150, 40), (cx - 128, 74), (cx - 52, 114)]), fill=(140, 225, 255, 255))
        d.polygon(E([(cx - 52, 114), (cx - 160, 84), (cx - 134, 108), (cx - 58, 130)]), fill=(180, 150, 255, 255))
        d.polygon(E([(cx + 40, 88), (cx + 150, 40), (cx + 128, 74), (cx + 52, 114)]), fill=(140, 225, 255, 255))
        d.polygon(E([(cx + 52, 114), (cx + 160, 84), (cx + 134, 108), (cx + 58, 130)]), fill=(180, 150, 255, 255))
        gema_redonda(d, cx, 88, 30, gema)
        d.ellipse(R(cx - 18, 88 - 18, cx + 18, 88 + 18), outline=(255, 255, 255, 210), width=2 * S)
        estrela(d, cx - 100, 56, 12, (255, 255, 255, 235))
        estrela(d, cx + 100, 56, 12, (255, 255, 255, 235))
    return img


def ornamento_base(rar, cfg):
    Wc, Hc = 460, 140
    img = Image.new("RGBA", (Wc * S, Hc * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx, by = 230, 140
    gema = cfg["gema"]
    if rar == "raro":
        return img
    if rar == "epico":
        d.rounded_rectangle(R(cx - 70, by - 48, cx + 70, by - 8), radius=10 * S, fill=(112, 74, 22, 255), outline=cfg["interna"], width=3 * S)
        for dx in (-40, 0, 40):
            gema_losango(d, cx + dx, by - 28, 8, gema)
    elif rar == "lendario":
        d.rounded_rectangle(R(cx - 104, by - 60, cx + 104, by - 8), radius=14 * S, fill=(104, 62, 10, 255), outline=cfg["interna"], width=4 * S)
        d.rounded_rectangle(R(cx - 92, by - 50, cx + 92, by - 18), radius=8 * S, outline=cfg["luz"], width=2 * S)
        gema_redonda(d, cx, by - 34, 15, gema)
        gema_losango(d, cx - 64, by - 34, 10, gema)
        gema_losango(d, cx + 64, by - 34, 10, gema)
        d.ellipse(R(cx - 118, by - 44, cx - 98, by - 24), outline=cfg["interna"], width=3 * S)
        d.ellipse(R(cx + 98, by - 44, cx + 118, by - 24), outline=cfg["interna"], width=3 * S)
    else:
        d.rounded_rectangle(R(cx - 136, by - 56, cx + 136, by - 8), radius=14 * S, fill=(26, 22, 78, 255), outline=(150, 240, 255, 255), width=4 * S)
        d.rounded_rectangle(R(cx - 122, by - 46, cx + 122, by - 16), radius=8 * S, outline=(200, 140, 255, 255), width=2 * S)
        gema_redonda(d, cx, by - 32, 15, gema)
        gema_losango(d, cx - 76, by - 32, 9, gema)
        gema_losango(d, cx + 76, by - 32, 9, gema)
        estrela(d, cx - 108, by - 32, 8, (255, 255, 255, 235))
        estrela(d, cx + 108, by - 32, 8, (255, 255, 255, 235))
    return img


def criar_moldura(rar):
    cfg = RARIDADES[rar]
    W, H = L * S, A * S
    b = cfg["borda"]
    base = Image.new("RGBA", (W, H), (0, 0, 0, 0))

    if cfg["brilho"]:
        cor, raio = cfg["brilho"]
        g = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        dg = ImageDraw.Draw(g)
        dg.rounded_rectangle(R(2, 2, L - 2, A - 2), radius=int(cfg["raio_ext"] * S), outline=cor, width=int(b * 0.8 * S))
        dg.rounded_rectangle(R(b, b, L - b, A - b), radius=int(cfg["raio_int"] * S), outline=cor, width=int(10 * S))
        g = g.filter(ImageFilter.GaussianBlur(raio * S))
        base = Image.alpha_composite(base, g)

    grad = gradiente((W, H), cfg["gradiente"])
    anel = mascara_anel((W, H), int(cfg["raio_ext"] * S), int(b * S), int(cfg["raio_int"] * S))
    camada = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    camada.paste(grad, (0, 0), anel)
    base = Image.alpha_composite(base, camada)

    det = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(det)
    d.rounded_rectangle(R(1, 1, L - 1, A - 1), radius=int(cfg["raio_ext"] * S), outline=cfg["externa"], width=3 * S)
    d.rounded_rectangle(R(b, b, L - b, A - b), radius=int(cfg["raio_int"] * S), outline=cfg["externa"], width=3 * S)
    d.rounded_rectangle(R(b + 6, b + 6, L - b - 6, A - b - 6), radius=max(4, cfg["raio_int"] - 5) * S, outline=cfg["interna"], width=2 * S)
    d.rounded_rectangle(R(9, 9, L - 9, A - 9), radius=max(4, cfg["raio_ext"] - 7) * S, outline=cfg["luz"], width=2 * S)
    d.rounded_rectangle(R(b - 9, b - 9, L - b + 9, A - b + 9), radius=max(4, cfg["raio_int"] + 5) * S, outline=cfg["sombra"], width=2 * S)

    canto = ornamento_canto(rar, cfg)
    C = canto.width
    det.alpha_composite(canto, (0, 0))
    det.alpha_composite(ImageOps.mirror(canto), (W - C, 0))
    det.alpha_composite(ImageOps.flip(canto), (0, H - C))
    det.alpha_composite(ImageOps.flip(ImageOps.mirror(canto)), (W - C, H - C))

    topo = ornamento_topo(rar, cfg)
    det.alpha_composite(topo, ((W - topo.width) // 2, 0))
    base_orn = ornamento_base(rar, cfg)
    det.alpha_composite(base_orn, ((W - base_orn.width) // 2, H - base_orn.height))

    if rar == "lendario":
        gema_losango(d, b / 2, A / 2, 20, cfg["gema"])
        gema_losango(d, L - b / 2, A / 2, 20, cfg["gema"])
    elif rar == "mitico":
        gema_redonda(d, b / 2, A / 2, 22, cfg["gema"])
        gema_redonda(d, L - b / 2, A / 2, 22, cfg["gema"])
        for dy in (-64, 64):
            estrela(d, b / 2, A / 2 + dy, 12, (255, 255, 255, 235))
            estrela(d, L - b / 2, A / 2 + dy, 12, (255, 255, 255, 235))

    base = Image.alpha_composite(base, det)
    return base.resize((L, A), Image.LANCZOS)


PREVIAS = [
    ("raro", "Aldren Valecor - Guerreiro.jpg"),
    ("epico", "Alys Ventor - Espadachim Mágico.jpg"),
    ("lendario", "Aurel Vésper - Cronomante.jpg"),
    ("mitico", "Odran Celestino - Arquimago.jpg"),
]


FONTES = Path(__file__).resolve().parent / "fonts"


def _fonte(tamanho, negrito=False):
    arquivo = FONTES / ("Cinzel.ttf" if negrito else "EBGaramond.ttf")
    if arquivo.exists():
        fonte = ImageFont.truetype(str(arquivo), tamanho)
        if negrito:
            try:
                fonte.set_variation_by_axes([700])
            except Exception:
                pass
        return fonte
    try:
        return ImageFont.load_default(size=tamanho)
    except TypeError:
        return ImageFont.load_default()


def desenhar_rotulo(imagem, nome, classe):
    """Desenha nome e classe no rodapé do card, como o rótulo do Godot."""
    d = ImageDraw.Draw(imagem)
    cx = L // 2
    d.text((cx, 1398), nome, font=_fonte(40, True), fill=(250, 245, 230), anchor="ms", stroke_width=4, stroke_fill=(5, 5, 12))
    d.text((cx, 1434), classe, font=_fonte(26), fill=(242, 209, 128), anchor="ms", stroke_width=3, stroke_fill=(5, 5, 12))


def gerar_previas():
    PREVIA.mkdir(parents=True, exist_ok=True)
    miniaturas = []
    for rar, foto_nome in PREVIAS:
        foto = Image.open(FOTOS / foto_nome).convert("RGBA")
        moldura = Image.open(SAIDA / f"moldura_{rar}.png").convert("RGBA")
        composta = Image.alpha_composite(foto, moldura).convert("RGB")
        nome, classe = foto_nome[:-4].rsplit(" - ", 1)
        desenhar_rotulo(composta, nome, classe)
        composta.save(PREVIA / f"previa_{rar}.jpg", quality=92)
        miniaturas.append(composta.resize((512, 768), Image.LANCZOS))
    painel = Image.new("RGB", (4 * 512 + 3 * 12, 768), (24, 26, 36))
    for i, mini in enumerate(miniaturas):
        painel.paste(mini, (i * (512 + 12), 0))
    painel.save(PREVIA / "molduras_preview.jpg", quality=92)


def main():
    SAIDA.mkdir(parents=True, exist_ok=True)
    for rar in RARIDADES:
        moldura = criar_moldura(rar)
        destino = SAIDA / f"moldura_{rar}.png"
        moldura.save(destino, "PNG", optimize=True)
        print(f"{destino.relative_to(RAIZ)}: {moldura.size} {destino.stat().st_size // 1024} KB")
    gerar_previas()
    print(f"Prévias em {PREVIA.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
