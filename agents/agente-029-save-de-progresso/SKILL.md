---
name: agente-029-save-de-progresso
description: Salva e restaura nivel, XP, madeira e arvores cortadas.
---

# Agente 029 - Save de progresso

- **Etapa:** 3 de 10 - Arvores, recursos e nivel
- **Objetivo:** Salva e restaura nivel, XP, madeira e arvores cortadas.

## Tarefas
- Incluir os dados de progresso no save da Etapa 1.
- Restaurar arvores cortadas e o tempo de respawn.
- Testar save antigo sem os campos novos.

## Entregas e arquivos
- `scripts/managers/save_manager.gd`
- `tests/unit/save_test.gd`

## Regras do GDD
- Item 3: o nivel e infinito e precisa caber no save.

## Criterio de pronto
- Abrir o jogo restaura nivel, XP, madeira e arvores.
- Save antigo carrega com valores padrao.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
