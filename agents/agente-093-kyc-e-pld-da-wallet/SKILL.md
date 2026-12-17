---
name: agente-093-kyc-e-pld-da-wallet
description: Define o fluxo de KYC e PLD apenas na carteira externa.
---

# Agente 093 - KYC e PLD da wallet

- **Etapa:** 10 de 10 - Blockchain, legal e lancamento
- **Objetivo:** Define o fluxo de KYC e PLD apenas na carteira externa.

## Tarefas
- Documentar que o jogo nao faz KYC nem guarda identificacao.
- Exibir aviso de KYC/PLD no vinculo da carteira.
- Definir limites de saque por conta.

## Entregas e arquivos
- `documentation/development/KYC_PLD.md`

## Regras do GDD
- Item 8: KYC e PLD exigidos apenas na wallet; o jogo so vincula a carteira.

## Criterio de pronto
- Jogo nao coleta documento nem identificacao.
- Aviso aparece antes do primeiro saque.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
