---
name: agente-066-anti-fraude-e-limites
description: Valida saldo, tetos e operacoes repetidas.
---

# Agente 066 - Anti-fraude e limites

- **Etapa:** 7 de 10 - Combinacao e economia
- **Objetivo:** Valida saldo, tetos e operacoes repetidas.

## Tarefas
- Validar saldo antes de qualquer operacao.
- Aplicar tetos diarios e idempotencia por pedido.
- Bloquear operacao duplicada em pouco tempo.

## Entregas e arquivos
- `scripts/systems/validacao_economia.gd`

## Regras do GDD
- Item 7 e 8: tetos diarios protegem a economia e a venda de moedas.

## Criterio de pronto
- Operacao repetida nao gera token extra.
- Teto diario nunca e ultrapassado.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
