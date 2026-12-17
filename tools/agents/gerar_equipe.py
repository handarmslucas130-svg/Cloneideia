#!/usr/bin/env python3
"""Gera a equipe de 100 agentes (skills), o indice, o roadmap e o checklist.

Uso: python3 tools/agents/gerar_equipe.py
Fonte dos dados: tools/agents/dados/etapa_01.py .. etapa_10.py
Saida:
  agents/NNN_slug/SKILL.md
  agents/INDICE.md
  documentation/ROADMAP_AGENTES.md
  documentation/CHECKLIST_PROJETO.md
"""
import importlib.util
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent.parent
DADOS = Path(__file__).resolve().parent / "dados"


def carregar_etapas():
    etapas = []
    for n in range(1, 11):
        arq = DADOS / f"etapa_{n:02d}.py"
        spec = importlib.util.spec_from_file_location(f"etapa_{n:02d}", arq)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        etapas.append(mod.ETAPA)
    return etapas


LIMITES = """## Limites
- Trabalhe so neste escopo. Nao edite arquivos de outros agentes sem pedir.
- Nao faca commit. Nao guarde segredo nem peca chave privada.
- Rode a checagem minima antes de entregar e diga o que foi verificado.
"""


def skill(etapa_id, etapa_titulo, numero, a):
    slug, nome, objetivo, tarefas, arquivos, aceite, gdd = a
    nome_skill = f"agente-{numero:03d}-{slug}"
    linhas = [
        "---",
        f"name: {nome_skill}",
        f"description: {objetivo}",
        "---",
        "",
        f"# Agente {numero:03d} - {nome}",
        "",
        f"- **Etapa:** {etapa_id} de 10 - {etapa_titulo}",
        f"- **Objetivo:** {objetivo}",
        "",
        "## Tarefas",
    ]
    linhas += [f"- {t}" for t in tarefas]
    linhas += ["", "## Entregas e arquivos"]
    linhas += [f"- `{x}`" for x in arquivos]
    linhas += ["", "## Regras do GDD", f"- {gdd}", "", "## Criterio de pronto"]
    linhas += [f"- {x}" for x in aceite]
    linhas += ["", LIMITES.rstrip(), ""]
    return nome_skill, "\n".join(linhas)


ANALISE = """## A. Analise do projeto (estado verificado em 17/12/2026)

### Pronto
- [x] GDD completo em `README.md` (itens 1 a 10, 50 classes, sem pendencias).
- [x] 50 fotos de personagens em `assets/characters/`, uma por classe, com rodape oculto.
- [x] Originais com rodape em `backups/emergency/characters_originais/` (50).
- [x] 4 molduras de raridade e previas em `documentation/systems/molduras/`.
- [x] 145 sprites fatiados (arvores, objetos, terreno) e catalogo `scripts/core/catalogo_sprites.gd`.
- [x] Fabrica de Sprite2D (`scripts/utilities/fabrica_sprite.gd`) e card com rotulo (`scripts/systems/moldura_personagem.gd`).
- [x] Galeria de sprites em `scenes/main/main.tscn` (cena principal atual).
- [x] Simuladores `tests/unit/loot-test.mjs` e `tests/unit/nft-battle-test.mjs`.
- [x] Ferramentas em `tools/asset_import/` (fatiar, molduras, ocultar rodape).
- [x] Pastas padrao criadas, `.gitignore`, `CHANGELOG.md`, backup e log de recuperacao.
- [x] Commit `58b4e6f` enviado para a branch atual.

### Falta (o jogo ainda nao existe)
- [ ] Jogo jogavel: nao ha cena de mundo, jogador, arvores jogaveis, castelos nem HUD.
- [ ] `project.godot` ainda se chama "Ideia - Galeria de Sprites" e nao tem mapa de entrada nem autoloads.
- [ ] Pastas vazias: `data/*`, `scenes/*` (menos main), `scripts/characters|enemies|combat|inventory|maps`, `resources/*`, `assets/audio`, `assets/fonts`, `assets/icons`, `assets/effects`, `assets/enemies`, `addons`.
- [ ] Regras do GDD so existem em JavaScript (testes); nao ha codigo GDScript de nivel, castelos, tokens, NFTs, gacha, combinacao nem batalha.
- [ ] Sem save/load, sem tema de UI, sem audio, sem servidor, sem blockchain, sem textos legais, sem CI.
- [ ] Sem testes de integracao nem de regressao; `tests/integration/` e `tests/regression/` vazios.
- [ ] Sem licenca dos assets externos (fontes Cinzel e EB Garamond em `tools/asset_import/fonts/`).

### Riscos e pontos de atencao
- [ ] Custodia de tokens, venda entre jogadores e gacha com valor real: revisar com advogado (itens 8, 9).
- [ ] Nada de chave privada no jogo; hash da carteira e dado pessoal (LGPD).
- [ ] Probabilidades do gacha e do pool devem ficar visiveis no jogo (CDC art. 37).
- [ ] O jogo nao pode prometer lucro nem vender pacote aleatorio para menores.
- [ ] Simuladores em JS e regras em GDScript podem divergir: manter uma fonte ou testes cruzados.
"""


def main():
    etapas = carregar_etapas()
    pasta_agents = RAIZ / "agents"
    indice = ["# Indice dos 100 agentes", "",
              "Cada agente tem um skill em `agents/<nome>/SKILL.md`.", "",
              "| Nº | Agente | Etapa | Objetivo |", "|---:|---|---|---|"]
    roadmap = ["# Roadmap por etapas", "",
               "Projeto: MMORPG de castelos com blockchain (GDD em `README.md`), feito em Godot 4.4.", "",
               "Ordem: cada etapa depende da anterior. Agentes de uma etapa rodam em rodadas de ate 6 subagentes.", ""]
    checklist = ["# Checklist do projeto", "",
                 "Marque `[x]` so quando a entrega existir e a checagem passar.", "", ANALISE]
    total = 0
    for etapa in etapas:
        eid, titulo, resumo, gdd, resumo_curto, agentes = etapa
        roadmap += [f"## Etapa {eid} - {titulo}", "", resumo, "",
                    f"**Skills:** 10 agentes (`agente-{total + 1:03d}` a `agente-{total + 10:03d}`).", "",
                    "| Agente | Objetivo |", "|---|---|"]
        checklist += ["", f"## Etapa {eid} - {titulo}", ""]
        for a in agentes:
            total += 1
            nome_skill, texto = skill(eid, titulo, total, a)
            pasta = pasta_agents / nome_skill
            pasta.mkdir(parents=True, exist_ok=True)
            (pasta / "SKILL.md").write_text(texto, encoding="utf-8")
            slug, nome, objetivo, tarefas, arquivos, aceite, _gdd = a
            indice.append(f"| {total:03d} | [{nome}]({nome_skill}/SKILL.md) | {eid} | {objetivo} |")
            roadmap.append(f"| [{total:03d} {nome}](agente-{total:03d}-{slug}/SKILL.md) | {objetivo} |")
            checklist.append(f"- **Agente {total:03d} - {nome}**")
            checklist += [f"  - [ ] {t}" for t in tarefas]
        roadmap += ["", "**Critério de aceite da etapa:** " + resumo_curto, ""]
    if total != 100:
        raise SystemExit(f"Esperado 100 agentes, gerado {total}")
    (pasta_agents / "INDICE.md").write_text("\n".join(indice) + "\n", encoding="utf-8")
    (RAIZ / "documentation" / "ROADMAP_AGENTES.md").write_text("\n".join(roadmap) + "\n", encoding="utf-8")
    checklist += ["", "## B. Definicao de pronto do projeto", "",
                  "- [ ] Jogo abre pelo menu, entra no mundo e salva o progresso.",
                  "- [ ] Regras do GDD conferem com os testes unitarios.",
                  "- [ ] Servidor valida todas as regras e o cliente so exibe.",
                  "- [ ] Probabilidades e textos legais publicados no jogo.",
                  "- [ ] Testes unitarios, de integracao e de regressao passam no CI.",
                  ""]
    (RAIZ / "documentation" / "CHECKLIST_PROJETO.md").write_text("\n".join(checklist) + "\n", encoding="utf-8")
    print(f"Agentes gerados: {total}")
    print("Arquivos: agents/INDICE.md, documentation/ROADMAP_AGENTES.md, documentation/CHECKLIST_PROJETO.md")


if __name__ == "__main__":
    main()
