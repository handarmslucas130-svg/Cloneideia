---
name: agente-045-loot-minimo-do-castelo
description: Calcula o loot minimo e o texto de descricao do castelo.
---

# Agente 045 - Loot minimo do castelo

- **Etapa:** 5 de 10 - Mineracao e tokens
- **Objetivo:** Calcula o loot minimo e o texto de descricao do castelo.

## Tarefas
- Juntar token comum mais os tokens da raridade fixa.
- Gerar descricao legivel do loot.
- Atualizar quando o tier ultramitico for liberado.

## Entregas e arquivos
- `scripts/systems/loot_castelo.gd`

## Regras do GDD
- Item 6.1: loot minimo e o comum mais os tokens da raridade fixa; no 900º castelo tudo e liberado.

## Criterio de pronto
- Loot minimo sempre inclui o comum.
- Descricao muda quando todas as raridades sao liberadas.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
