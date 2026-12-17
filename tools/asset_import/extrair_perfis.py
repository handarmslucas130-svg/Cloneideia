#!/usr/bin/env python3
"""Extrai a imagem de perfil (retrato) de cada foto de personagem.

Gera em assets/characters/profiles/ uma imagem recortada da regiao superior
central de cada foto, seguindo o padrao de nome "Nome - Classe.jpg".
"""
from pathlib import Path
from PIL import Image

RAIZ = Path(__file__).resolve().parent.parent.parent
ORIGEM = RAIZ / "assets" / "characters"
SAIDA = RAIZ / "assets" / "characters" / "profiles"

# Regiao superior central (captura cabeca/ombros na maioria das fotos).
X0, Y0, X1, Y1 = 256, 64, 768, 576
TAMANHO = (256, 256)

def main() -> None:
    SAIDA.mkdir(parents=True, exist_ok=True)
    total = 0
    for caminho in sorted(ORIGEM.glob("*.jpg")):
        if caminho.parent.name == "profiles":
            continue
        imagem = Image.open(caminho).convert("RGB")
        recorte = imagem.crop((X0, Y0, X1, Y1)).resize(TAMANHO, Image.LANCZOS)
        destino = SAIDA / caminho.name
        recorte.save(destino, "JPEG", quality=95, optimize=True)
        total += 1
    print(f"Perfis gerados: {total} em {SAIDA.relative_to(RAIZ)}")

if __name__ == "__main__":
    main()
