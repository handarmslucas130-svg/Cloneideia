---
name: agente-004-autoloads-e-sinais
description: Cria o estado global e o barramento de eventos do jogo.
---

# Agente 004 - Autoloads e sinais

- **Etapa:** 1 de 10 - Fundacao e arquitetura
- **Objetivo:** Cria o estado global e o barramento de eventos do jogo.

## Tarefas
- Criar autoload de estado do jogo (jogador, sessao, relogio).
- Criar barramento de sinais (arvore cortada, castelo conquistado, token ganho).
- Registrar autoloads no `project.godot`.

## Entregas e arquivos
- `scripts/managers/estado_jogo.gd`
- `scripts/managers/eventos.gd`
- `project.godot`

## Regras do GDD
- A hash do jogador (item 1) fica no estado de sessao, nunca a chave privada.

## Criterio de pronto
- Sinais documentados e sem dependencia circular.
- Jogo inicia com estado valido.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
