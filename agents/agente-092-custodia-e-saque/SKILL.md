---
name: agente-092-custodia-e-saque
description: Implementa o saque de tokens e NFTs para a carteira externa.
---

# Agente 092 - Custodia e saque

- **Etapa:** 10 de 10 - Blockchain, legal e lancamento
- **Objetivo:** Implementa o saque de tokens e NFTs para a carteira externa.

## Tarefas
- Criar pedido de saque com confirmacao.
- Debitar custodia so depois de confirmar o envio.
- Registrar comprovante e historico.

## Entregas e arquivos
- `scripts/systems/saque.gd`
- `documentation/systems/SAQUE.md`

## Regras do GDD
- Item 8: custodia com saque decidido pelo jogador.

## Criterio de pronto
- Saque confirmado debita uma vez so.
- Falha devolve o saldo.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
