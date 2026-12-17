---
name: agente-021-corte-de-arvores
description: Cria a interacao de cortar arvore com tempo de corte.
---

# Agente 021 - Corte de arvores

- **Etapa:** 3 de 10 - Arvores, recursos e nivel
- **Objetivo:** Cria a interacao de cortar arvore com tempo de corte.

## Tarefas
- Detectar arvore mais proxima na acao interagir.
- Mostrar progresso de corte e remover a arvore ao terminar.
- Emitir sinal de arvore cortada com posicao e tipo.

## Entregas e arquivos
- `scripts/systems/corte_arvore.gd`
- `scripts/maps/arvore.gd`

## Regras do GDD
- Item 2: o jogador corta arvores para chegar ao castelo e sobe de nivel.

## Criterio de pronto
- Cortar arvore remove o sprite e libera a colisao.
- Corte so acontece dentro da distancia certa.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
