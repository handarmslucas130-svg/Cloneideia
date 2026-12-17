---
name: agente-088-filas-e-sessoes
description: Automatiza sessoes de 10h e 22h, entrega de tokens e mensagens gerais.
---

# Agente 088 - Filas e sessoes

- **Etapa:** 9 de 10 - Servidor e MMO
- **Objetivo:** Automatiza sessoes de 10h e 22h, entrega de tokens e mensagens gerais.

## Tarefas
- Criar tarefas agendadas para inicio e fim de sessao.
- Entregar tokens do pool e disparar mensagens gerais.
- Repor tetos diarios as 10h.

## Entregas e arquivos
- `server/jobs/`

## Regras do GDD
- Item 6.1: duas sessoes de 12h por dia, 10h e 22h, com 500 tokens cada.

## Criterio de pronto
- Sessao roda no horario de Brasilia.
- Falha em uma tarefa e registrada e repetida.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
