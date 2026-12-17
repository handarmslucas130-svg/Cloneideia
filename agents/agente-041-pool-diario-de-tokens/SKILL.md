---
name: agente-041-pool-diario-de-tokens
description: Monta o pool de 1.000 tokens por dia e as duas sessoes de 500.
---

# Agente 041 - Pool diario de tokens

- **Etapa:** 5 de 10 - Mineracao e tokens
- **Objetivo:** Monta o pool de 1.000 tokens por dia e as duas sessoes de 500.

## Tarefas
- Implementar a tabela de tokens por raridade (220 a 1).
- Passar tiers bloqueados para o comum.
- Dividir em duas sessoes de 500, alternando o token impar.

## Entregas e arquivos
- `scripts/systems/pool_tokens.gd`
- `data/configurations/tokens.json`

## Regras do GDD
- Item 6.1 e 6.2: 1.000 tokens por dia, 500 por sessao, composicao fixa.

## Criterio de pronto
- Cada sessao fecha exatamente 500 tokens.
- Tier bloqueado nunca aparece no pool.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
