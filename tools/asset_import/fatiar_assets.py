#!/usr/bin/env python3
"""Fatia os sprites das pastas assets, castle e castle-asse.

Cada folha (sprite sheet) é segmentada em componentes, o fundo xadrez é
removido (inclusive o que aparece dentro de arcos, escudos e vãos), cada
sprite é salvo em PNG com transparência e o catálogo GDScript é gerado.

Uso: python3 tools/fatiar_assets.py
Requer Pillow: python3 -m pip install --user --break-system-packages pillow
"""
from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parent.parent.parent
ARQUIVO_CATALOGO = RAIZ / "scripts" / "core" / "catalogo_sprites.gd"

# Limites do fundo xadrez (cinza claro e branco). O fundo só é removido se
# estiver ligado à borda da imagem, para não furar partes claras dos sprites.
FUNDO_MIN = 212
FUNDO_CROMA = 20
FRANJA_MIN = 190
FRANJA_CROMA = 30
FRANJA_PASSES = 2

# Xadrez fechado dentro de um sprite (vãos, arcos, espaços entre barras).
XADREZ_MIN = 228
XADREZ_CROMA = 12
XADREZ_AREA_MIN = 30
XADREZ_NUCLEO_MIN = 6
XADREZ_FAIXA_AREA_MIN = 150
XADREZ_FAIXA_LARGURA = 14

# Componentes menores que esta fração do maior componente da célula somem.
FRAGMENTO_MIN = 0.03

PACOTES = [
    {
        "chave": "assets/arvores_1",
        "grupo": "assets",
        "titulo": "Assets — Árvores 1",
        "pasta": "assets/environment/trees/arvores_1",
        "arquivo": "assets/environment/trees/originais/0ce06757-b973-4850-94ed-e2ff5586491b.jpg",
        "colunas": 4,
        "linhas": 4,
        "itens": [
            ("carvalho_ancestral", "Carvalho Ancestral"),
            ("bosque_de_betulas", "Bosque de Bétulas"),
            ("pinheiro_sombrio", "Pinheiro Sombrio"),
            ("pinheiro_alto", "Pinheiro Alto"),
            ("arvore_amarela", "Árvore Amarela"),
            ("arvore_vermelha", "Árvore Vermelha"),
            ("arvore_lilas", "Árvore Lilás"),
            ("arvore_florida_branca", "Árvore Florida Branca"),
            ("oliveira", "Oliveira"),
            ("carvalho_frondoso", "Carvalho Frondoso"),
            ("cipreste", "Cipreste"),
            ("castanheiro", "Castanheiro"),
            ("arvore_frutifera_amarela", "Árvore Frutífera Amarela"),
            ("espruce_azul", "Espruce Azul"),
            ("arvore_outonal", "Árvore Outonal"),
            ("arvore_azul_espirito", "Árvore Azul Espírito"),
        ],
    },
    {
        "chave": "assets/arvores_2",
        "grupo": "assets",
        "titulo": "Assets — Árvores 2",
        "pasta": "assets/environment/trees/arvores_2",
        "arquivo": "assets/environment/trees/originais/37984e22-05dc-4d9b-96bc-3ba750c7af53.jpg",
        "colunas": 3,
        "linhas": 2,
        "itens": [
            ("carvalho", "Carvalho"),
            ("pinheiro", "Pinheiro"),
            ("macieira", "Macieira"),
            ("arvore_outonal", "Árvore Outonal"),
            ("arvore_florida", "Árvore Florida"),
            ("arvore_morta", "Árvore Morta"),
        ],
    },
    {
        "chave": "assets/arvores_3",
        "grupo": "assets",
        "titulo": "Assets — Árvores 3",
        "pasta": "assets/environment/trees/arvores_3",
        "arquivo": "assets/environment/trees/originais/af8f94c5-f44c-4c2a-9c55-1833799ad27f.jpg",
        "colunas": 4,
        "linhas": 4,
        "itens": [
            ("carvalho_grande", "Carvalho Grande"),
            ("arvore_frondosa", "Árvore Frondosa"),
            ("pinheiro", "Pinheiro"),
            ("macieira", "Macieira"),
            ("arvore_outonal_laranja", "Árvore Outonal Laranja"),
            ("arvore_vermelha", "Árvore Vermelha"),
            ("cerejeira_em_flor", "Cerejeira em Flor"),
            ("betula", "Bétula"),
            ("cipreste", "Cipreste"),
            ("abeto", "Abeto"),
            ("arvore_pequena_florida", "Árvore Pequena Florida"),
            ("arvore_morta", "Árvore Morta"),
            ("arvore_verde_clara", "Árvore Verde Clara"),
            ("salgueiro_chorao", "Salgueiro Chorão"),
            ("arvore_frutifera", "Árvore Frutífera"),
            ("arvore_azul_magica", "Árvore Azul Mágica"),
        ],
    },
    {
        "chave": "assets/fazenda",
        "grupo": "assets",
        "titulo": "Assets — Fazenda",
        "pasta": "assets/environment/objects/fazenda",
        "arquivo": "assets/environment/objects/originais/164e2cb6-0093-4e3c-bb9b-2361eb12ccc4.jpg",
        "colunas": 4,
        "linhas": 4,
        "itens": [
            ("macieira", "Macieira"),
            ("cesto_de_macas", "Cesto de Maçãs"),
            ("abrigo_de_lenha", "Abrigo de Lenha"),
            ("relogio_de_sol", "Relógio de Sol"),
            ("quadro_de_avisos", "Quadro de Avisos"),
            ("potes_de_argila", "Potes de Argila"),
            ("varal_de_roupas", "Varal de Roupas"),
            ("forno_de_pedra", "Forno de Pedra"),
            ("arado", "Arado"),
            ("horta_cercada", "Horta Cercada"),
            ("feixes_de_trigo", "Feixes de Trigo"),
            ("espantalho", "Espantalho"),
            ("cocho_de_pedra", "Cocho de Pedra"),
            ("boneco_de_treino", "Boneco de Treino"),
            ("portao_de_ferro", "Portão de Ferro"),
            ("santuario_em_chamas", "Santuário em Chamas"),
        ],
    },
    {
        "chave": "assets/mobilia",
        "grupo": "assets",
        "titulo": "Assets — Mobília",
        "pasta": "assets/environment/objects/mobilia",
        "arquivo": "assets/environment/objects/originais/536aa8e4-8003-4517-9a58-1953d5bfc8a8.jpg",
        "colunas": 4,
        "linhas": 4,
        "itens": [
            ("trono", "Trono"),
            ("mesa_de_banquete", "Mesa de Banquete"),
            ("cadeira", "Cadeira"),
            ("tapete_vermelho", "Tapete Vermelho"),
            ("estandarte_azul", "Estandarte Azul"),
            ("armadura", "Armadura"),
            ("guarda_roupa", "Guarda-roupa"),
            ("estante", "Estante"),
            ("lareira", "Lareira"),
            ("castical", "Castiçal"),
            ("lustre", "Lustre"),
            ("atril", "Atril"),
            ("vitral", "Vitral"),
            ("porta_arqueada", "Porta Arqueada"),
            ("pilar_de_pedra", "Pilar de Pedra"),
            ("suporte_de_escudo", "Suporte de Escudo"),
        ],
    },
    {
        "chave": "assets/vila",
        "grupo": "assets",
        "titulo": "Assets — Vila",
        "pasta": "assets/environment/objects/vila",
        "arquivo": "assets/environment/objects/originais/7b09ae1a-6ac6-4ec8-8dc2-d7cbeee23460.jpg",
        "colunas": 4,
        "linhas": 4,
        "itens": [
            ("carvalho", "Carvalho"),
            ("pinheiro", "Pinheiro"),
            ("arbusto", "Arbusto"),
            ("canteiro_de_flores", "Canteiro de Flores"),
            ("toco", "Toco"),
            ("pilha_de_troncos", "Pilha de Troncos"),
            ("carrinho_de_mao", "Carrinho de Mão"),
            ("barraca", "Barraca"),
            ("casa", "Casa"),
            ("forja", "Forja"),
            ("capela", "Capela"),
            ("torre_de_vigia", "Torre de Vigia"),
            ("arco_de_pedra", "Arco de Pedra"),
            ("monte_de_feno", "Monte de Feno"),
            ("fogueira", "Fogueira"),
            ("horta", "Horta"),
        ],
    },
    {
        "chave": "assets/mercado",
        "grupo": "assets",
        "titulo": "Assets — Mercado",
        "pasta": "assets/environment/objects/mercado",
        "arquivo": "assets/environment/objects/originais/7da3dcea-3b39-4004-acc1-417f1fb69a4c.jpg",
        "colunas": 4,
        "linhas": 4,
        "itens": [
            ("barraca_de_mercado", "Barraca de Mercado"),
            ("poste_de_luz", "Poste de Luz"),
            ("lapide", "Lápide"),
            ("estandarte_em_branco", "Estandarte em Branco"),
            ("bigorna", "Bigorna"),
            ("suporte_de_armas", "Suporte de Armas"),
            ("barris", "Barris"),
            ("sacos_de_grao", "Sacos de Grão"),
            ("banco", "Banco"),
            ("arco_de_pedra", "Arco de Pedra"),
            ("guarita", "Guarita"),
            ("cerca_viva", "Cerca Viva"),
            ("praca_de_pedra", "Praça de Pedra"),
            ("encruzilhada_de_terra", "Encruzilhada de Terra"),
            ("cerca_de_estacas", "Cerca de Estacas"),
            ("casa_com_placa", "Casa com Placa"),
        ],
    },
    {
        "chave": "assets/construcoes",
        "grupo": "assets",
        "titulo": "Assets — Construções",
        "pasta": "assets/environment/objects/construcoes",
        "arquivo": "assets/environment/objects/originais/acff0d1f-e4d0-46d7-9d8d-8f4f87ff486a.jpg",
        "colunas": 4,
        "linhas": 4,
        "itens": [
            ("casa_da_vila", "Casa da Vila"),
            ("casa_do_conselho", "Casa do Conselho"),
            ("celeiro", "Celeiro"),
            ("celeiro_sobre_pilares", "Celeiro sobre Pilares"),
            ("torre_de_madeira", "Torre de Madeira"),
            ("ruina_de_pedra", "Ruína de Pedra"),
            ("portao_da_cidade", "Portão da Cidade"),
            ("santuario", "Santuário"),
            ("ponte_de_madeira", "Ponte de Madeira"),
            ("escada_de_pedra", "Escada de Pedra"),
            ("poco_com_telhado", "Poço com Telhado"),
            ("carroca_coberta", "Carroça Coberta"),
            ("forja", "Forja"),
            ("horta_murada", "Horta Murada"),
            ("palicada", "Palicada"),
            ("bau", "Baú"),
        ],
    },
    {
        "chave": "assets/terreno",
        "grupo": "assets",
        "titulo": "Assets — Terreno",
        "pasta": "assets/tilesets/terreno",
        "arquivo": "assets/tilesets/originais/df7b8e95-23bc-452b-b038-1c847f77f3fb.jpg",
        "colunas": 4,
        "linhas": 4,
        "itens": [
            ("grama", "Grama"),
            ("grama_florida", "Grama Florida"),
            ("grama_com_folhas", "Grama com Folhas"),
            ("estrada_de_terra", "Estrada de Terra"),
            ("calcada_de_pedra", "Calçada de Pedra"),
            ("caminho_de_terra", "Caminho de Terra"),
            ("cerca_viva_reta", "Cerca Viva Reta"),
            ("cerca_viva_canto", "Cerca Viva Canto"),
            ("cerca_de_madeira", "Cerca de Madeira"),
            ("placa_de_madeira", "Placa de Madeira"),
            ("poste_de_lanterna", "Poste de Lanterna"),
            ("barril", "Barril"),
            ("caixote", "Caixote"),
            ("poco_de_pedra", "Poço de Pedra"),
            ("barraca_de_mercado", "Barraca de Mercado"),
            ("muro_de_pedra", "Muro de Pedra"),
        ],
    },
    {
        "chave": "castle",
        "grupo": "castle",
        "titulo": "Castelos (castle)",
        "pasta": "assets/environment/objects/castelos/castle",
        "itens": [
            ("castelo_do_porto", "Castelo do Porto", "assets/environment/objects/castelos/originais/10267f4a-1665-4a07-a187-3c473cc72d3b.jpg"),
            ("castelo_real", "Castelo Real", "assets/environment/objects/castelos/originais/45777fd7-5c8d-4b9d-b94e-14bc35816a65.jpg"),
            ("castelo_do_deserto", "Castelo do Deserto", "assets/environment/objects/castelos/originais/4bca96a1-8718-4086-b38a-89449b9d9727.jpg"),
            ("castelo_do_leao", "Castelo do Leão", "assets/environment/objects/castelos/originais/56bfdc8d-8876-428e-bc96-7c714f94073b.jpg"),
            ("castelo_da_floresta", "Castelo da Floresta", "assets/environment/objects/castelos/originais/80a7ad29-8133-48bb-9f83-bccc710ac321.jpg"),
            ("castelo_escarlate", "Castelo Escarlate", "assets/environment/objects/castelos/originais/8cb4c41d-93f1-4eff-aa81-91878a570508.jpg"),
            ("castelo_dourado", "Castelo Dourado", "assets/environment/objects/castelos/originais/ab1e112f-f018-4cca-b7e5-ea0acc9871d1.jpg"),
            ("castelo_azul", "Castelo Azul", "assets/environment/objects/castelos/originais/cc24bc34-9b17-4e27-a98a-07c67d65c0f5.jpg"),
        ],
    },
    {
        "chave": "castle_asse",
        "grupo": "castle_asse",
        "titulo": "Castelos (castle-asse)",
        "pasta": "assets/environment/objects/castelos/castle_asse",
        "itens": [
            ("castelo_obsidiana", "Castelo de Obsidiana", "assets/environment/objects/castelos/originais/2f4dc447-0da2-423f-a201-14077bc92de3.jpg"),
            ("fortaleza_do_leao", "Fortaleza do Leão", "assets/environment/objects/castelos/originais/894284e5-c446-4136-8721-f0d5743d8f27.jpg"),
            ("castelo_do_lis", "Castelo do Lis", "assets/environment/objects/castelos/originais/9dab2b94-db9d-4bfb-b10a-6425765e8146.jpg"),
        ],
    },
]


def remover_fundo(imagem: Image.Image) -> Image.Image:
    """Remove o fundo xadrez ligado à borda e devolve a imagem em RGBA."""
    rgb = imagem.convert("RGB")
    largura, altura = rgb.size
    px = rgb.load()

    candidato = bytearray(largura * altura)
    for y in range(altura):
        base = y * largura
        for x in range(largura):
            r, g, b = px[x, y]
            menor = r if r < g else g
            if b < menor:
                menor = b
            maior = r if r > g else g
            if b > maior:
                maior = b
            if menor >= FUNDO_MIN and maior - menor <= FUNDO_CROMA:
                candidato[base + x] = 1

    fundo = bytearray(largura * altura)
    pilha: list[int] = []

    def tentar(indice: int) -> None:
        if candidato[indice] and not fundo[indice]:
            fundo[indice] = 1
            pilha.append(indice)

    for x in range(largura):
        tentar(x)
        tentar((altura - 1) * largura + x)
    for y in range(altura):
        tentar(y * largura)
        tentar(y * largura + largura - 1)

    while pilha:
        indice = pilha.pop()
        x = indice % largura
        y = indice // largura
        if x > 0:
            tentar(indice - 1)
        if x < largura - 1:
            tentar(indice + 1)
        if y > 0:
            tentar(indice - largura)
        if y < altura - 1:
            tentar(indice + largura)

    # Limpa a franja clara que sobrou encostada no fundo.
    for _ in range(FRANJA_PASSES):
        novos = []
        for y in range(altura):
            base = y * largura
            for x in range(largura):
                indice = base + x
                if fundo[indice]:
                    continue
                r, g, b = px[x, y]
                menor = min(r, g, b)
                if menor < FRANJA_MIN or max(r, g, b) - menor > FRANJA_CROMA:
                    continue
                vizinho = (
                    (x > 0 and fundo[indice - 1])
                    or (x < largura - 1 and fundo[indice + 1])
                    or (y > 0 and fundo[indice - largura])
                    or (y < altura - 1 and fundo[indice + largura])
                )
                if vizinho:
                    novos.append(indice)
        if not novos:
            break
        for indice in novos:
            fundo[indice] = 1

    saida = Image.new("RGBA", (largura, altura))
    alvo = saida.load()
    for y in range(altura):
        base = y * largura
        for x in range(largura):
            indice = base + x
            if not fundo[indice]:
                r, g, b = px[x, y]
                alvo[x, y] = (r, g, b, 255)
    return saida


def _componentes(mascara: bytearray, largura: int, altura: int) -> list[list[int]]:
    """Devolve os componentes ligados (4 vizinhos) de uma máscara binária."""
    rotulo = [-1] * (largura * altura)
    componentes: list[list[int]] = []
    for inicio in range(largura * altura):
        if not mascara[inicio] or rotulo[inicio] != -1:
            continue
        id_comp = len(componentes)
        rotulo[inicio] = id_comp
        pilha = [inicio]
        pixels: list[int] = []
        while pilha:
            indice = pilha.pop()
            pixels.append(indice)
            x = indice % largura
            y = indice // largura
            if x > 0 and mascara[indice - 1] and rotulo[indice - 1] == -1:
                rotulo[indice - 1] = id_comp
                pilha.append(indice - 1)
            if x < largura - 1 and mascara[indice + 1] and rotulo[indice + 1] == -1:
                rotulo[indice + 1] = id_comp
                pilha.append(indice + 1)
            if y > 0 and mascara[indice - largura] and rotulo[indice - largura] == -1:
                rotulo[indice - largura] = id_comp
                pilha.append(indice - largura)
            if y < altura - 1 and mascara[indice + largura] and rotulo[indice + largura] == -1:
                rotulo[indice + largura] = id_comp
                pilha.append(indice + largura)
        componentes.append(pixels)
    return componentes


def _caixa(pixels: list[int], largura: int) -> tuple[int, int, int, int]:
    min_x = max_x = pixels[0] % largura
    min_y = max_y = pixels[0] // largura
    for indice in pixels:
        x = indice % largura
        y = indice // largura
        if x < min_x:
            min_x = x
        if x > max_x:
            max_x = x
        if y < min_y:
            min_y = y
        if y > max_y:
            max_y = y
    return min_x, min_y, max_x, max_y


def _nucleos(pixels: list[int], tom: bytearray, alvo: int, largura: int, altura: int) -> int:
    """Conta pixels do tom certo com uma vizinhança 5x5 inteira do mesmo tom."""
    total = 0
    for indice in pixels:
        if tom[indice] != alvo:
            continue
        x = indice % largura
        y = indice // largura
        if x < 2 or y < 2 or x > largura - 3 or y > altura - 3:
            continue
        igual = True
        for dy in (-2, -1, 0, 1, 2):
            base = indice + dy * largura
            for dx in (-2, -1, 0, 1, 2):
                if tom[base + dx] != alvo:
                    igual = False
                    break
            if not igual:
                break
        if igual:
            total += 1
    return total


def remover_xadrez_interno(rgba: Image.Image) -> Image.Image:
    """Remove o xadrez que ficou fechado dentro do sprite (vãos, arcos, barras).

    Um vão de xadrez tem quadrados claros e cinzas com centros lisos (5x5).
    Pétalas e tecidos claros não têm os dois tons com centro liso, então ficam.
    """
    largura, altura = rgba.size
    dados = rgba.tobytes()
    candidato = bytearray(largura * altura)
    tom = bytearray(largura * altura)  # 1 = claro, 2 = cinza
    for indice in range(largura * altura):
        if dados[indice * 4 + 3] == 0:
            continue
        r = dados[indice * 4]
        g = dados[indice * 4 + 1]
        b = dados[indice * 4 + 2]
        menor = min(r, g, b)
        if menor >= XADREZ_MIN and max(r, g, b) - menor <= XADREZ_CROMA:
            candidato[indice] = 1
            tom[indice] = 1 if menor > 246 else 2

    apagar = bytearray(largura * altura)
    for pixels in _componentes(candidato, largura, altura):
        area = len(pixels)
        if area < XADREZ_AREA_MIN:
            continue
        claro = _nucleos(pixels, tom, 1, largura, altura)
        cinza = _nucleos(pixels, tom, 2, largura, altura)
        padrao = claro >= XADREZ_NUCLEO_MIN and cinza >= XADREZ_NUCLEO_MIN
        if not padrao and cinza >= 5 and claro == 0 and area >= XADREZ_FAIXA_AREA_MIN:
            x0, _, x1, _ = _caixa(pixels, largura)
            padrao = x1 - x0 + 1 <= XADREZ_FAIXA_LARGURA
        if padrao:
            for indice in pixels:
                apagar[indice] = 1

    if not any(apagar):
        return rgba
    dados = bytearray(dados)
    for indice in range(largura * altura):
        if apagar[indice]:
            base = indice * 4
            dados[base] = 0
            dados[base + 1] = 0
            dados[base + 2] = 0
            dados[base + 3] = 0
    return Image.frombytes("RGBA", (largura, altura), bytes(dados))


def recortar(imagem: Image.Image, margem: int = 2) -> Image.Image:
    caixa = imagem.getchannel("A").getbbox()
    if caixa is None:
        return imagem
    esquerda, topo, direita, base = caixa
    largura, altura = imagem.size
    esquerda = max(0, esquerda - margem)
    topo = max(0, topo - margem)
    direita = min(largura, direita + margem)
    base = min(altura, base + margem)
    return imagem.crop((esquerda, topo, direita, base))


def salvar(imagem: Image.Image, destino: Path) -> None:
    destino.parent.mkdir(parents=True, exist_ok=True)
    imagem.save(destino, "PNG", optimize=True)


def _mascara_alfa(rgba: Image.Image) -> bytearray:
    alfa = rgba.getchannel("A").tobytes()
    return bytearray(1 if valor else 0 for valor in alfa)


def extrair_folha(pacote: dict) -> list[tuple[Image.Image, str, str]]:
    """Segmenta a folha inteira e devolve um recorte RGBA por célula."""
    folha = Image.open(RAIZ / pacote["arquivo"])
    largura, altura = folha.size
    rgba = remover_xadrez_interno(remover_fundo(folha))
    componentes = _componentes(_mascara_alfa(rgba), largura, altura)

    colunas = pacote["colunas"]
    linhas = pacote["linhas"]
    celulas: list[list[tuple[list[int], tuple[int, int, int, int]]]] = [
        [] for _ in range(colunas * linhas)
    ]
    for pixels in componentes:
        caixa = _caixa(pixels, largura)
        centro_x = (caixa[0] + caixa[2]) / 2.0
        centro_y = (caixa[1] + caixa[3]) / 2.0
        coluna = min(colunas - 1, int(centro_x * colunas / largura))
        linha = min(linhas - 1, int(centro_y * linhas / altura))
        celulas[linha * colunas + coluna].append((pixels, caixa))

    saida: list[tuple[Image.Image, str, str]] = []
    for indice, (nome_arquivo, rotulo) in enumerate(pacote["itens"]):
        partes = celulas[indice]
        if not partes:
            raise SystemExit(f"célula vazia em {pacote['chave']}: {nome_arquivo}")
        maior = max(len(pixels) for pixels, _ in partes)
        manter = bytearray(largura * altura)
        x0 = y0 = 10**9
        x1 = y1 = -1
        for pixels, caixa in partes:
            if len(pixels) < maior * FRAGMENTO_MIN:
                continue
            for posicao in pixels:
                manter[posicao] = 255
            x0 = min(x0, caixa[0])
            y0 = min(y0, caixa[1])
            x1 = max(x1, caixa[2])
            y1 = max(y1, caixa[3])
        mascara = Image.frombytes("L", (largura, altura), bytes(manter))
        recorte = Image.new("RGBA", (largura, altura))
        recorte.paste(rgba, (0, 0), mascara)
        recorte = recorte.crop((x0, y0, x1 + 1, y1 + 1))
        saida.append((recortar(recorte), nome_arquivo, rotulo))
    return saida


def extrair_castelo(caminho: str) -> Image.Image:
    rgba = remover_xadrez_interno(remover_fundo(Image.open(RAIZ / caminho)))
    return recortar(rgba)


def escapar(texto: str) -> str:
    return texto.replace("\\", "\\\\").replace('"', '\\"')


def processar_pacote(pacote: dict) -> list[dict]:
    itens = []
    pasta = RAIZ / pacote["pasta"]
    if "arquivo" in pacote:
        recortes = extrair_folha(pacote)
        for imagem, nome_arquivo, rotulo in recortes:
            destino = pasta / f"{nome_arquivo}.png"
            salvar(imagem, destino)
            itens.append(
                {
                    "id": f"{pacote['chave']}/{nome_arquivo}",
                    "nome": rotulo,
                    "grupo": pacote["grupo"],
                    "pacote": pacote["chave"],
                    "arquivo": "res://" + destino.relative_to(RAIZ).as_posix(),
                    "origem": pacote["arquivo"],
                }
            )
        print(f"{pacote['chave']}: {len(itens)} sprites de {pacote['arquivo']}")
    else:
        for nome_arquivo, rotulo, origem in pacote["itens"]:
            destino = pasta / f"{nome_arquivo}.png"
            salvar(extrair_castelo(origem), destino)
            itens.append(
                {
                    "id": f"{pacote['chave']}/{nome_arquivo}",
                    "nome": rotulo,
                    "grupo": pacote["grupo"],
                    "pacote": pacote["chave"],
                    "arquivo": "res://" + destino.relative_to(RAIZ).as_posix(),
                    "origem": origem,
                }
            )
        print(f"{pacote['chave']}: {len(itens)} sprites")
    return itens


def gerar_catalogo(itens: list[dict]) -> None:
    linhas = [
        "extends RefCounted",
        "## Catálogo de sprites gerado por tools/fatiar_assets.py. Não edite à mão.",
        "## Cada item vira um Sprite2D ao passar o id para FabricaSprite.criar(id).",
        "",
        "const SPRITES: Array = [",
    ]
    for item in itens:
        linhas.append(
            '\t{{"id": "{id}", "nome": "{nome}", "grupo": "{grupo}", "pacote": "{pacote}", '
            '"arquivo": "{arquivo}", "origem": "{origem}"}},'.format(
                id=escapar(item["id"]),
                nome=escapar(item["nome"]),
                grupo=escapar(item["grupo"]),
                pacote=escapar(item["pacote"]),
                arquivo=escapar(item["arquivo"]),
                origem=escapar(item["origem"]),
            )
        )
    linhas.append("]")
    linhas.append("")
    linhas.append("const PACOTES: Array = [")
    for pacote in PACOTES:
        linhas.append(
            '\t{{"chave": "{chave}", "titulo": "{titulo}", "grupo": "{grupo}"}},'.format(
                chave=escapar(pacote["chave"]),
                titulo=escapar(pacote["titulo"]),
                grupo=escapar(pacote["grupo"]),
            )
        )
    linhas.extend(
        [
            "]",
            "",
            "",
            "## Devolve os dados de um sprite pelo id, ou um dicionário vazio.",
            "static func obter(id: String) -> Dictionary:",
            "\tfor item: Dictionary in SPRITES:",
            '\t\tif item["id"] == id:',
            "\t\t\treturn item",
            "\treturn {}",
            "",
            "",
            "## Devolve todos os sprites de um pacote, na ordem do catálogo.",
            "static func itens_do_pacote(chave: String) -> Array:",
            "\tvar lista: Array = []",
            "\tfor item: Dictionary in SPRITES:",
            '\t\tif item["pacote"] == chave:',
            "\t\t\tlista.append(item)",
            "\treturn lista",
            "",
            "",
            "## Devolve o rótulo de um grupo para os botões da galeria.",
            "static func rotulo_grupo(chave: String) -> String:",
            "\tmatch chave:",
            '\t\t"todos":',
            '\t\t\treturn "Todos"',
            '\t\t"assets":',
            '\t\t\treturn "Assets"',
            '\t\t"castle":',
            '\t\t\treturn "Castelos"',
            '\t\t"castle_asse":',
            '\t\t\treturn "Castelo-asse"',
            "\treturn chave.capitalize()",
            "",
        ]
    )
    ARQUIVO_CATALOGO.write_text("\n".join(linhas), encoding="utf-8")


def main() -> None:
    todos: list[dict] = []
    for pacote in PACOTES:
        todos.extend(processar_pacote(pacote))
    gerar_catalogo(todos)
    print(f"Total: {len(todos)} sprites")
    print(f"Catálogo: {ARQUIVO_CATALOGO.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
