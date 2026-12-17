---
name: agente-086-regras-no-servidor
description: Move as regras do GDD para o servidor e valida toda acao.
---

# Agente 086 - Regras no servidor

- **Etapa:** 9 de 10 - Servidor e MMO
- **Objetivo:** Move as regras do GDD para o servidor e valida toda acao.

## Tarefas
- Portar regras de nivel, castelos, tokens, NFTs e economia.
- Validar distancia, tempo, saldo e posse no servidor.
- Rejeitar acoes fora das regras.

## Entregas e arquivos
- `server/rules/`
- `tests/integration/regras_test`

## Regras do GDD
- Itens 3 a 7: todas as regras fechadas no GDD.

## Criterio de pronto
- Cliente nao consegue burlar regra.
- Regras do servidor batem com os testes unitarios.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
