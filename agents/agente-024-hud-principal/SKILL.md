---
name: agente-024-hud-principal
description: Cria o HUD com nivel, XP, madeira, relogio e objetivo atual.
---

# Agente 024 - HUD principal

- **Etapa:** 3 de 10 - Arvores, recursos e nivel
- **Objetivo:** Cria o HUD com nivel, XP, madeira, relogio e objetivo atual.

## Tarefas
- Criar barra de XP com nivel e proximo nivel.
- Mostrar madeira, relogio da sessao e dica de interacao.
- Atualizar tudo por sinais, sem consultar regras a cada quadro.

## Entregas e arquivos
- `scenes/UI/hud.tscn`
- `scripts/ui/hud.gd`

## Regras do GDD
- Item 3 e 6.1: nivel, XP e horario das sessoes ficam visiveis.

## Criterio de pronto
- HUD atualiza ao cortar arvore e ao subir de nivel.
- HUD usa o tema global.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
