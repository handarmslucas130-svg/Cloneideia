---
name: agente-052-gerador-de-nft
description: Gera NFTs com raridade, atributos e ID unico.
---

# Agente 052 - Gerador de NFT

- **Etapa:** 6 de 10 - NFTs, gacha e cards
- **Objetivo:** Gera NFTs com raridade, atributos e ID unico.

## Tarefas
- Sortear raridade (50%, 30%, 15%, 5%).
- Sortear cada atributo de 90% a 100% do teto da raridade.
- Gerar ID unico e impedir carta repetida.

## Entregas e arquivos
- `scripts/systems/gerador_nft.gd`

## Regras do GDD
- Item 7.1: fracao 25%, 50%, 75%, 100%; sorteio de 90% a 100% do teto.

## Criterio de pronto
- Atributos ficam dentro da faixa da raridade.
- Nenhum NFT repete classe, raridade e 7 atributos.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
