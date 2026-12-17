---
name: agente-087-seguranca-e-lgpd
description: Protege a API e trata a hash como dado pessoal.
---

# Agente 087 - Seguranca e LGPD

- **Etapa:** 9 de 10 - Servidor e MMO
- **Objetivo:** Protege a API e trata a hash como dado pessoal.

## Tarefas
- Aplicar rate limit, validacao de entrada e HTTPS.
- Coletar so o necessario e documentar a base legal.
- Criar rotina de exclusao de dados do jogador.

## Entregas e arquivos
- `documentation/development/SEGURANCA_LGPD.md`
- `server/security/`

## Regras do GDD
- Item 1: a hash e dado pessoal (LGPD); coletar so o necessario.

## Criterio de pronto
- Nenhum segredo no repositorio.
- Documento explica coleta, uso e exclusao.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
