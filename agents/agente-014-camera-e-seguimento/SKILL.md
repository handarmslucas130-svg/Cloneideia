---
name: agente-014-camera-e-seguimento
description: Faz a camera seguir o jogador com suavidade e limites.
---

# Agente 014 - Camera e seguimento

- **Etapa:** 2 de 10 - Mundo e mapa
- **Objetivo:** Faz a camera seguir o jogador com suavidade e limites.

## Tarefas
- Criar camera com follow suave e zoom ajustavel.
- Impedir a camera de sair dos limites do mapa.
- Adicionar tremor curto ao cortar arvore ou atacar.

## Entregas e arquivos
- `scripts/maps/camera_jogador.gd`
- `scenes/maps/camera.tscn`

## Regras do GDD
- A camera fica no chunk atual e nao forca carregar o mapa todo.

## Criterio de pronto
- Camera segue sem saltos e respeita os limites.
- Zoom funciona em 1280x720 e 1920x1080.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
