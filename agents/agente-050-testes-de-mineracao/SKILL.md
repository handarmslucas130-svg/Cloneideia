---
name: agente-050-testes-de-mineracao
description: Porta os testes de loot para GDScript e cruza com o simulador JS.
---

# Agente 050 - Testes de mineracao

- **Etapa:** 5 de 10 - Mineracao e tokens
- **Objetivo:** Porta os testes de loot para GDScript e cruza com o simulador JS.

## Tarefas
- Testar pool, sessoes, corrida e bonus.
- Conferir totais de 500 e 1.000 tokens.
- Comparar resultados com `tests/unit/loot-test.mjs`.

## Entregas e arquivos
- `tests/unit/mineracao_test.gd`

## Regras do GDD
- Item 6: regras fechadas e ja simuladas em `tests/unit/loot-test.mjs`.

## Criterio de pronto
- Testes passam no Godot headless.
- Regras em GDScript e JS concordam.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
