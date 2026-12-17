---
name: agente-005-save-e-carregamento
description: Implementa save/load local em JSON na pasta `user://`.
---

# Agente 005 - Save e carregamento

- **Etapa:** 1 de 10 - Fundacao e arquitetura
- **Objetivo:** Implementa save/load local em JSON na pasta `user://`.

## Tarefas
- Criar `SaveManager` com salvar, carregar e apagar.
- Versionar o formato do save e tratar arquivo ausente ou corrompido.
- Salvar posicao, nivel, XP, madeira e castelos do jogador.

## Entregas e arquivos
- `scripts/managers/save_manager.gd`
- `data/configurations/`

## Regras do GDD
- Progresso local vale so no prototipo; na Etapa 9 o servidor guarda o estado.

## Criterio de pronto
- Fechar e abrir o jogo restaura o progresso.
- Save corrompido nao derruba o jogo.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
