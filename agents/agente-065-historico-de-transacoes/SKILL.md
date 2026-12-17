---
name: agente-065-historico-de-transacoes
description: Registra combinacoes, trocas, recargas e envios.
---

# Agente 065 - Historico de transacoes

- **Etapa:** 7 de 10 - Combinacao e economia
- **Objetivo:** Registra combinacoes, trocas, recargas e envios.

## Tarefas
- Criar registro com data, tipo, custo e resultado.
- Mostrar historico em tela.
- Exportar historico em JSON.

## Entregas e arquivos
- `scripts/systems/historico.gd`
- `scenes/UI/historico.tscn`

## Regras do GDD
- Item 8: custodia e vendas exigem rastro para auditoria e PLD.

## Criterio de pronto
- Toda operacao gera um registro.
- Historico sobrevive ao save.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
