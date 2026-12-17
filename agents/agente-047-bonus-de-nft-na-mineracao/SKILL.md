---
name: agente-047-bonus-de-nft-na-mineracao
description: Aplica os bonus do NFT na velocidade e no tier acima.
---

# Agente 047 - Bonus de NFT na mineracao

- **Etapa:** 5 de 10 - Mineracao e tokens
- **Objetivo:** Aplica os bonus do NFT na velocidade e no tier acima.

## Tarefas
- Aplicar +1% a +20% de velocidade antes de 900 castelos.
- Aplicar +5% a +15% de chance de subir um tier.
- Com 900+ castelos, o bonus so gera ultramitico.

## Entregas e arquivos
- `scripts/systems/bonus_nft.gd`

## Regras do GDD
- Item 7: dois bonus independentes por NFT; a partir de 900 castelos o segundo so gera ultramitico.

## Criterio de pronto
- Bonus de velocidade nao vale depois de 900 castelos.
- Bonus de chance respeita o tier acima do liberado.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
