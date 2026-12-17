---
name: agente-072-dano-e-defesa
description: Implementa a formula de dano fisico e magico e o custo de MP.
---

# Agente 072 - Dano e defesa

- **Etapa:** 8 de 10 - Batalha e personagens
- **Objetivo:** Implementa a formula de dano fisico e magico e o custo de MP.

## Tarefas
- Dano = maior(1; arredondar(ataque x 1.000 / (1.000 + defesa))).
- Ataque magico custa 100 de MP.
- Usar magia quando ha MP e o dano magico e maior ou igual ao fisico.

## Entregas e arquivos
- `scripts/combat/dano.gd`

## Regras do GDD
- Item 7.1: dano base e escolha entre fisico e magico com custo de 100 de MP.

## Criterio de pronto
- Dano nunca e menor que 1.
- Escolha de ataque segue a regra.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
