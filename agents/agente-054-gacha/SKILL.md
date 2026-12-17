---
name: agente-054-gacha
description: Implementa o sorteio de NFT com as probabilidades publicadas.
---

# Agente 054 - Gacha

- **Etapa:** 6 de 10 - NFTs, gacha e cards
- **Objetivo:** Implementa o sorteio de NFT com as probabilidades publicadas.

## Tarefas
- Sortear classe, raridade e os dois bonus de forma independente.
- Usar pesos 21 - b (velocidade) e 16 - b (chance).
- Registrar o resultado do sorteio.

## Entregas e arquivos
- `scripts/systems/gacha.gd`

## Regras do GDD
- Item 7: bonus +1% a +20% e +5% a +15%, sorteados de forma independente.

## Criterio de pronto
- Chances conferem com as tabelas do GDD.
- Bonus maximo (+20% e +15%) sai com 0,0075%.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
