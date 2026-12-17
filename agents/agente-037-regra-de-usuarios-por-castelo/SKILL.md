---
name: agente-037-regra-de-usuarios-por-castelo
description: Implementa M(U), o acumulador P e a quantidade de castelos C(U).
---

# Agente 037 - Usuarios por castelo

- **Etapa:** 4 de 10 - Castelos e conquista
- **Objetivo:** Implementa M(U), o acumulador P e a quantidade de castelos C(U).

## Tarefas
- Implementar M_base por bloco de 100 usuarios e bonus por escala.
- Implementar acumulador P e nascimento de castelos.
- Conferir a tabela de referencia do GDD.

## Entregas e arquivos
- `scripts/systems/regra_castelos.gd`
- `tests/unit/regra_castelos_test.gd`

## Regras do GDD
- Item 5: ate o 100º castelo cada usuario gera um; depois cada castelo custa M usuarios.

## Criterio de pronto
- Tabela do GDD (100, 200, 500, 1.000, 2.000, 10.000) bate.
- Acumulador P nunca fica negativo.

## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
