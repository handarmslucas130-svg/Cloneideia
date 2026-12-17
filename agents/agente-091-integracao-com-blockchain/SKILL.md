---
name: agente-091-integracao-com-blockchain
description: Le a carteira do jogador e prepara o envio de tokens e NFTs.
---

# Agente 091 - Integracao com blockchain

- **Etapa:** 10 de 10 - Blockchain, legal e lancamento
- **Objetivo:** Le a carteira do jogador e prepara o envio de tokens e NFTs.

## Tarefas
- Conectar carteira externa so para leitura de endereco e assinatura.
- Preparar envio de tokens e NFTs para a carteira.
- Tratar falha de rede e taxa sem perder saldo.

## Entregas e arquivos
- `scripts/systems/blockchain.gd`
- `documentation/systems/BLOCKCHAIN.md`

## Regras do GDD
- Item 8: o jogo guarda tokens em custodia e o jogador decide quando enviar.

## Criterio de pronto
- Carteira vincula sem pedir chave privada.
- Envio so acontece com pedido do jogador.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
