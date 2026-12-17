---
name: agente-075-simulador-de-batalha-no-jogo
description: Roda todos contra todos dentro do jogo para medir balanceamento.
---

# Agente 075 - Simulador de batalha

- **Etapa:** 8 de 10 - Batalha e personagens
- **Objetivo:** Roda todos contra todos dentro do jogo para medir balanceamento.

## Tarefas
- Gerar 200 NFTs (50 classes x 4 raridades).
- Rodar 19.900 batalhas e somar vitorias por classe e raridade.
- Comparar com `tests/unit/nft-battle-test.mjs`.

## Entregas e arquivos
- `tests/unit/batalha_simulacao.gd`

## Regras do GDD
- Item 7.1: teste de 200 NFTs e 19.900 batalhas ja existe em JS.

## Criterio de pronto
- Resultado bate com o simulador JS para a mesma semente.
- Tempo dentro do limite de 10 s.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
