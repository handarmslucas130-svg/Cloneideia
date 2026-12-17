---
name: agente-073-critico-e-sorte
description: Aplica a chance de critico do atributo sor.
---

# Agente 073 - Critico e sorte

- **Etapa:** 8 de 10 - Batalha e personagens
- **Objetivo:** Aplica a chance de critico do atributo sor.

## Tarefas
- Calcular critico = 0,1% + (sor - 100) x 99,9 / 900.
- Multiplicar o dano por 1,5 no critico.
- Registrar critico no log da batalha.

## Entregas e arquivos
- `scripts/combat/critico.gd`

## Regras do GDD
- Item 7.1: critico de 0,1% a 100% pelo sor, dano 1,5x.

## Criterio de pronto
- Chance fica entre 0,1% e 100%.
- Dano critico e 1,5x.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
