---
name: agente-023-xp-e-nivel
description: Implementa a formula de XP e nivel do GDD.
---

# Agente 023 - XP e nivel

- **Etapa:** 3 de 10 - Arvores, recursos e nivel
- **Objetivo:** Implementa a formula de XP e nivel do GDD.

## Tarefas
- Implementar XP por arvore = 10 e R(L) = 50 x L x (L+1).
- Implementar XP acumulado XP(L) = 50 x (L-1) x L x (L+1) / 3.
- Subir varios niveis de uma vez e nivel sem limite maximo.

## Entregas e arquivos
- `scripts/systems/nivel.gd`

## Regras do GDD
- Item 3: toda arvore da 10 XP; R(L) = 50 x L x (L+1); nivel infinito.

## Criterio de pronto
- Tabela do GDD (niveis 1, 2, 3, 4, 5, 10, 20, 50) bate exatamente.
- Nivel nao tem teto.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
