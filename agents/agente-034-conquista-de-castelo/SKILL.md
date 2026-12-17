---
name: agente-034-conquista-de-castelo
description: Implementa o fluxo de conquista e os 30 min de defesa.
---

# Agente 034 - Conquista de castelo

- **Etapa:** 4 de 10 - Castelos e conquista
- **Objetivo:** Implementa o fluxo de conquista e os 30 min de defesa.

## Tarefas
- Criar estados: livre, em conquista, em defesa, dominado.
- Contar 30 min de defesa e so entao dar posse.
- Proteger contra castelo vago so depois dos 30 min.

## Entregas e arquivos
- `scripts/systems/conquista.gd`
- `scenes/UI/castelo.tscn`

## Regras do GDD
- Item 4: depois de dominar, o jogador tem 30 min para defender.

## Criterio de pronto
- Conquista so termina depois dos 30 min de defesa.
- Castelo vago nao conta antes do prazo.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
