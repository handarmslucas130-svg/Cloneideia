---
name: agente-048-tetos-diarios-de-mineracao
description: Controla os tetos diarios e a reposicao as 10h.
---

# Agente 048 - Tetos diarios

- **Etapa:** 5 de 10 - Mineracao e tokens
- **Objetivo:** Controla os tetos diarios e a reposicao as 10h.

## Tarefas
- Limitar o bonus a 1 ultramitico por dia.
- Repor contadores as 10h de Brasilia.
- Exibir cota do dia no HUD.

## Entregas e arquivos
- `scripts/systems/tetos_diarios.gd`

## Regras do GDD
- Item 7: bonus gera no maximo 1 ultramitico por dia, reposto as 10h.

## Criterio de pronto
- Contador nunca passa do teto.
- Reposicao acontece as 10h.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
