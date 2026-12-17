---
name: agente-013-floresta-procedural
description: Distribui arvores do catalogo pelo mapa e abre espaco para o novo jogador.
---

# Agente 013 - Floresta procedural

- **Etapa:** 2 de 10 - Mundo e mapa
- **Objetivo:** Distribui arvores do catalogo pelo mapa e abre espaco para o novo jogador.

## Tarefas
- Sortear arvores dos pacotes `assets/arvores_1..3` com regras de densidade.
- Abrir clareira no spawn e ao redor do castelo do jogador.
- Guardar cada arvore com id, tipo, posicao e se foi cortada.

## Entregas e arquivos
- `scripts/maps/floresta.gd`
- `scripts/maps/arvore.gd`

## Regras do GDD
- Item 2: ao criar usuario, uma arvore sai para abrir espaco para o jogador e o castelo.

## Criterio de pronto
- Floresta recarrega igual pela semente.
- Nenhuma arvore nasce em cima do spawn, do castelo ou da estrada.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
