---
name: agente-043-corrida-pela-senha
description: Define o vencedor do token pela velocidade de mineracao.
---

# Agente 043 - Corrida pela senha

- **Etapa:** 5 de 10 - Mineracao e tokens
- **Objetivo:** Define o vencedor do token pela velocidade de mineracao.

## Tarefas
- Calcular velocidade = 10 x nivel.
- Sortear o vencedor com chance = velocidade / soma das velocidades.
- Igualar a chance de todos a partir de 900 castelos.

## Entregas e arquivos
- `scripts/systems/corrida_mineracao.gd`

## Regras do GDD
- Item 6.2: velocidade = 10 x nivel; a partir de 900 castelos a chance fica igual.

## Criterio de pronto
- Distribuicao de vitorias bate com a chance teorica.
- Com 900 castelos, todos tem a mesma chance.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
