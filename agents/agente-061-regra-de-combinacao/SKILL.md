---
name: agente-061-regra-de-combinacao
description: Implementa a combinacao de 10 tokens do mesmo tier por 10 moedas.
---

# Agente 061 - Regra de combinacao

- **Etapa:** 7 de 10 - Combinacao e economia
- **Objetivo:** Implementa a combinacao de 10 tokens do mesmo tier por 10 moedas.

## Tarefas
- Consumir 10 tokens do mesmo tier e 10 moedas.
- Sortear sucesso com chance de 0,001% no comum, caindo 10x por tier.
- No sucesso gerar 1 token do tier acima; na falha devolver 1 token do tier usado.

## Entregas e arquivos
- `scripts/systems/combinacao.gd`

## Regras do GDD
- Item 6.3: 10 tokens do mesmo tier + 10 moedas; chance cai um zero por tier.

## Criterio de pronto
- Custo e resultado seguem o GDD.
- Ultramitico nao combina.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
