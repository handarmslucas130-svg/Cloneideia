---
name: agente-019-ciclo-dia-e-noite
description: Adiciona iluminacao e cor do ambiente por horario.
---

# Agente 019 - Ciclo dia e noite

- **Etapa:** 2 de 10 - Mundo e mapa
- **Objetivo:** Adiciona iluminacao e cor do ambiente por horario.

## Tarefas
- Criar `CanvasModulate` com curva por hora do dia.
- Sincronizar o ciclo com o relogio de jogo.
- Adicionar luz fraca ao redor de fogueiras e castelos.

## Entregas e arquivos
- `scripts/maps/ciclo_dia_noite.gd`
- `scenes/maps/mundo.tscn`

## Regras do GDD
- Item 6.1: o dia tem sessoes as 10h e as 22h (horario de Brasilia).

## Criterio de pronto
- Dia e noite mudam sem custo alto de quadro.
- Ciclo pode ser desligado nas opcoes.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
