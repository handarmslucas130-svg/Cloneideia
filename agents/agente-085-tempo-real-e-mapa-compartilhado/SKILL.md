---
name: agente-085-tempo-real-e-mapa-compartilhado
description: Sincroniza jogadores, arvores e castelos em tempo real.
---

# Agente 085 - Tempo real e mapa

- **Etapa:** 9 de 10 - Servidor e MMO
- **Objetivo:** Sincroniza jogadores, arvores e castelos em tempo real.

## Tarefas
- Enviar posicao e eventos por WebSocket.
- Mostrar outros jogadores e castelos no mapa.
- Tratar entrada e saida de jogadores.

## Entregas e arquivos
- `server/realtime/`
- `scripts/managers/rede.gd`

## Regras do GDD
- Item 2: mapa imenso compartilhado; item 4: castelos disputados por varios jogadores.

## Criterio de pronto
- Dois clientes veem um ao outro se mover.
- Queda de conexao nao trava o mapa.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
