---
name: agente-081-arquitetura-do-servidor
description: Escolhe a tecnologia do servidor e desenha a comunicacao com o Godot.
---

# Agente 081 - Arquitetura do servidor

- **Etapa:** 9 de 10 - Servidor e MMO
- **Objetivo:** Escolhe a tecnologia do servidor e desenha a comunicacao com o Godot.

## Tarefas
- Comparar opcoes (Node proprio, Supabase, Convex) e escolher uma.
- Definir protocolo: HTTP para acoes e WebSocket para tempo real.
- Registrar a decisao em ADR.

## Entregas e arquivos
- `documentation/architecture/ADR_SERVIDOR.md`
- `server/`

## Regras do GDD
- Item 1: a hash do jogador e o endereco da carteira; mineracao e envio acontecem no servidor.

## Criterio de pronto
- Decisao registrada com custo e limites.
- Cliente Godot sabe falar com o servidor.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
