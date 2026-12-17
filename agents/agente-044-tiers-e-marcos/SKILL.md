---
name: agente-044-tiers-e-marcos
description: Controla a liberacao das 10 raridades por marco de 100 castelos.
---

# Agente 044 - Tiers e marcos

- **Etapa:** 5 de 10 - Mineracao e tokens
- **Objetivo:** Controla a liberacao das 10 raridades por marco de 100 castelos.

## Tarefas
- Definir marcos de 1 a 900 castelos.
- Informar o maior tier liberado e o proximo marco.
- Disparar mensagem geral ao liberar tier.

## Entregas e arquivos
- `scripts/systems/tiers.gd`
- `data/configurations/tiers.json`

## Regras do GDD
- Item 6.1: a cada 100 castelos, uma nova raridade e desbloqueada.

## Criterio de pronto
- Marco libera o tier certo.
- Tier ultramitico so libera no 900º castelo.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
