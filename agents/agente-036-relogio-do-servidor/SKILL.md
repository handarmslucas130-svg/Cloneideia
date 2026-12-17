---
name: agente-036-relogio-do-servidor
description: Cria o relogio de jogo com hora de Brasilia e tempo acelerado para teste.
---

# Agente 036 - Relogio de jogo

- **Etapa:** 4 de 10 - Castelos e conquista
- **Objetivo:** Cria o relogio de jogo com hora de Brasilia e tempo acelerado para teste.

## Tarefas
- Criar relogio com hora atual de Brasilia.
- Permitir acelerar o tempo em teste.
- Emitir sinais de virada de hora e de sessao.

## Entregas e arquivos
- `scripts/systems/relogio.gd`
- `tests/unit/relogio_test.gd`

## Regras do GDD
- Item 6.1: os horarios sao de Brasilia; o relogio real sera do servidor na Etapa 9.

## Criterio de pronto
- Relogio acerta a hora de Brasilia.
- Modo de teste permite pular para 10h e 22h.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
