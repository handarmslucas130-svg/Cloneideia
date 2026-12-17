---
name: agente-046-inventario-de-tokens
description: Cria a carteira interna de tokens do jogador.
---

# Agente 046 - Carteira de tokens

- **Etapa:** 5 de 10 - Mineracao e tokens
- **Objetivo:** Cria a carteira interna de tokens do jogador.

## Tarefas
- Guardar saldo por raridade.
- Adicionar e consumir tokens com validacao.
- Emitir sinal de mudanca de saldo.

## Entregas e arquivos
- `scripts/inventory/carteira_tokens.gd`

## Regras do GDD
- Item 6.2: os tokens ficam em custodia no jogo ate o jogador decidir enviar.

## Criterio de pronto
- Saldo nunca fica negativo.
- Carteira guarda os 10 tiers.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
