---
name: agente-026-respawn-de-arvores
description: Faz arvores cortadas crescerem de novo depois de um tempo.
---

# Agente 026 - Respawn de arvores

- **Etapa:** 3 de 10 - Arvores, recursos e nivel
- **Objetivo:** Faz arvores cortadas crescerem de novo depois de um tempo.

## Tarefas
- Definir tempo de respawn por tipo de arvore.
- Recriar a arvore no mesmo lugar com colisao e sprite.
- Guardar o estado no save.

## Entregas e arquivos
- `scripts/maps/floresta.gd`
- `scripts/systems/respawn.gd`

## Regras do GDD
- Item 2: o mapa e imenso e coberto por arvores; o respawn evita mapa vazio.

## Criterio de pronto
- Arvore volta depois do tempo e nao duplica.
- Respawn nao acontece em cima do jogador.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
