---
name: agente-082-contas-e-carteira
description: Cria conta por hash de carteira sem pedir chave privada.
---

# Agente 082 - Contas e carteira

- **Etapa:** 9 de 10 - Servidor e MMO
- **Objetivo:** Cria conta por hash de carteira sem pedir chave privada.

## Tarefas
- Criar conta unica por hash de carteira.
- Vincular carteira sem pedir chave privada nem frase semente.
- Criar sessao com token de acesso.

## Entregas e arquivos
- `server/auth/`
- `scripts/managers/sessao.gd`

## Regras do GDD
- Item 1: a hash e unica e publica; nunca pedir a chave privada.

## Criterio de pronto
- Mesma carteira sempre gera a mesma conta.
- Nenhum campo de chave privada existe no banco.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
