#!/usr/bin/env python3
"""Oculta o nome e a classe impressos no rodapé das fotos dos personagens.

Antes de alterar, guarda as fotos originais em backups/emergency/characters_originais/.
Aplica desfoque e escurecimento progressivo no rodapé de cada foto, para o texto
sumir e o rótulo do card (nome e classe) ficar legível por cima.

Uso: python3 tools/asset_import/ocultar_rodape.py
Requer Pillow: python3 -m pip install --user --break-system-packages pillow
"""
import shutil
from pathlib import Path

from PIL import Image, ImageFilter

RAIZ = Path(__file__).resolve().parent.parent.parent
FOTOS = RAIZ / "assets" / "characters"
BACKUP = RAIZ / "backups" / "emergency" / "characters_originais"

L, A = 1024, 1536

# Desfoque progressivo: começa em 1320 e fica total a partir de 1395.
DESFOQUE_INICIO = 1320
DESFOQUE_FIM = 1395
DESFOQUE_RAIO = 22

# Escurecimento progressivo: começa em 1310 e chega ao máximo em 1398.
ESCURO_INICIO = 1310
ESCURO_FIM = 1398
ESCURO_MAX = 0.80
COR_ESCURA = (10, 12, 22)


def mascara_vertical(inicio: int, fim: int, maximo: int) -> Image.Image:
    coluna = Image.new("L", (1, A), 0)
    for y in range(A):
        if y < inicio:
            valor = 0
        elif y >= fim:
            valor = maximo
        else:
            valor = int(round(maximo * (y - inicio) / (fim - inicio)))
        coluna.putpixel((0, y), valor)
    return coluna.resize((L, A), Image.NEAREST)


def processar(caminho: Path) -> None:
    BACKUP.mkdir(parents=True, exist_ok=True)
    original = BACKUP / caminho.name
    if not original.exists():
        shutil.copy2(caminho, original)

    imagem = Image.open(original).convert("RGB")
    if imagem.size != (L, A):
        imagem = imagem.resize((L, A), Image.LANCZOS)

    borrada = imagem.filter(ImageFilter.GaussianBlur(DESFOQUE_RAIO))
    mascara_desfoque = mascara_vertical(DESFOQUE_INICIO, DESFOQUE_FIM, 255)
    imagem = Image.composite(borrada, imagem, mascara_desfoque)

    escuro = Image.new("RGB", (L, A), COR_ESCURA)
    mascara_escuro = mascara_vertical(ESCURO_INICIO, ESCURO_FIM, int(255 * ESCURO_MAX))
    imagem = Image.composite(escuro, imagem, mascara_escuro)

    imagem.save(caminho, "JPEG", quality=95, optimize=True)


def main() -> None:
    fotos = sorted(FOTOS.glob("*.jpg"))
    for caminho in fotos:
        processar(caminho)
    print(f"Fotos processadas: {len(fotos)}")
    print(f"Originais guardadas em {BACKUP.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
