---
name: agente-035-sessoes-de-12h
description: Implementa as sessoes de 10h e 22h e a expulsao no fim da sessao.
---

# Agente 035 - Sessoes de 12h

- **Etapa:** 4 de 10 - Castelos e conquista
- **Objetivo:** Implementa as sessoes de 10h e 22h e a expulsao no fim da sessao.

## Tarefas
- Criar duas sessoes de 12h por dia (10h e 22h, Brasilia).
- No fim da sessao, expulsar donos e devolver castelos aos bots.
- Iniciar novo ciclo de conquista.

## Entregas e arquivos
- `scripts/systems/sessoes.gd`

## Regras do GDD
- Item 4 e 6.1: duas sessoes de 12h por dia, 10h e 22h (horario de Brasilia).

## Criterio de pronto
- Sessao fecha as 10h e as 22h em ponto.
- Fim da sessao zera donos e reinicia o ciclo.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
