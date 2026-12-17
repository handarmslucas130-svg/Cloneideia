---
name: agente-012-gerador-de-mapa
description: Gera o mapa grande por codigo, em pedacos (chunks), com semente.
---

# Agente 012 - Gerador de mapa

- **Etapa:** 2 de 10 - Mundo e mapa
- **Objetivo:** Gera o mapa grande por codigo, em pedacos (chunks), com semente.

## Tarefas
- Gerar chao e estradas a partir de ruido e semente.
- Carregar e descarregar chunks conforme a camera.
- Salvar a semente no save.

## Entregas e arquivos
- `scripts/maps/gerador_mapa.gd`
- `scenes/maps/mundo.tscn`

## Regras do GDD
- Item 2: mapa imenso gerado por codigo, nao feito a mao.

## Criterio de pronto
- Mapa de 400x400 tiles ou mais gera e recarrega iguais com a mesma semente.
- So os chunks visiveis ficam na arvore de cena.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
