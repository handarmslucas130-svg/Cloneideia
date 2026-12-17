---
name: agente-042-prova-de-trabalho
description: Cria a senha do token por hash com prova de trabalho.
---

# Agente 042 - Prova de trabalho

- **Etapa:** 5 de 10 - Mineracao e tokens
- **Objetivo:** Cria a senha do token por hash com prova de trabalho.

## Tarefas
- Gerar semente aleatoria e achar nonce com SHA-256.
- Definir dificuldade por numero de zeros.
- Validar a senha encontrada.

## Entregas e arquivos
- `scripts/systems/prova_trabalho.gd`

## Regras do GDD
- Item 6.1: cada token tem uma senha por prova de trabalho, semelhante ao Bitcoin.

## Criterio de pronto
- Senha valida com o nonce e a semente.
- Mesma semente gera sempre a mesma senha.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
