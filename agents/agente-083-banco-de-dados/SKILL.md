---
name: agente-083-banco-de-dados
description: Modela e cria o banco de usuarios, castelos, tokens, NFTs e sessoes.
---

# Agente 083 - Banco de dados

- **Etapa:** 9 de 10 - Servidor e MMO
- **Objetivo:** Modela e cria o banco de usuarios, castelos, tokens, NFTs e sessoes.

## Tarefas
- Escrever esquema com chaves e indices.
- Criar migracoes versionadas.
- Criar dados iniciais de configuracao (tiers, classes).

## Entregas e arquivos
- `server/db/migrations/`
- `server/db/schema.sql`

## Regras do GDD
- Itens 4 a 7: castelos, tokens, NFTs e sessoes precisam de persistencia.

## Criterio de pronto
- Migracoes rodam do zero sem erro.
- Esquema cobre todas as entidades do GDD.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
