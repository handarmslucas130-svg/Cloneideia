---
name: agente-038-mensagens-gerais
description: Cria o aviso global de liberacao de raridade.
---

# Agente 038 - Mensagens gerais

- **Etapa:** 4 de 10 - Castelos e conquista
- **Objetivo:** Cria o aviso global de liberacao de raridade.

## Tarefas
- Criar fila de mensagens gerais.
- Enviar 'Drop do token (raridade) liberado' ao atingir cada marco.
- Mostrar a mensagem no HUD por alguns segundos.

## Entregas e arquivos
- `scripts/managers/mensagens_gerais.gd`
- `scenes/UI/aviso_global.tscn`

## Regras do GDD
- Item 6.2: ao atingir cada marco, o jogo envia mensagem geral para todos.

## Criterio de pronto
- Mensagem sai uma vez por marco.
- Aviso aparece para todos os jogadores locais.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
