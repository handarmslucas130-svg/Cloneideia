# CHANGELOG

## [0.5.3] — 2026-12-17

- HUD atualizado com o script de layout fornecido: múltiplos botões de personagem, fechar, opções de personagem (TextureButtons) e troca do retrato do HUD ao selecionar.
- Painel de personagem agora exibe 4 opções de personagem.

## [0.5.2] — 2026-12-17

- Tela do jogo (HUD) em `scenes/UI/tela_jogo.tscn` + `scripts/ui/hud_jogo.gd`, com botões LOJA/Configurações/Personagem, barra de XP animada e painéis.
- Mapa com grama (`assets/tilesets/terreno/grama.png`) e 28 árvores em `scripts/environment/mundo.gd`.
- Árvores cortáveis: `scripts/environment/arvore.gd` + `scenes/environment/arvore.tscn`: animação de queda, toco com raiz, regeneração após 15 s.
- Tela inicial agora leva à tela do jogo.

## [0.5.1] — 2026-12-17

- Tela inicial em `scenes/UI/tela_inicial.tscn` + `scripts/ui/tela_inicial.gd`, com a imagem `assets/title_screen.png`, brilho no botão "Jogar" e área de clique.
- Cena principal do projeto passa a ser a tela inicial; a galeria continua em `scenes/main/main.tscn`.

## [0.5.0] — 2026-12-17

- Equipe de 100 agentes em `agents/` (10 etapas × 10 skills), com índice em `agents/INDICE.md`.
- Roadmap por etapas em `documentation/ROADMAP_AGENTES.md`.
- Checklist do projeto em `documentation/CHECKLIST_PROJETO.md`, com análise do estado atual.
- Gerador reproduzível em `tools/agents/gerar_equipe.py` e dados em `tools/agents/dados/`.

## [0.4.0] — 2026-12-17

- Projeto organizado nas pastas padrão: `assets/`, `scenes/`, `scripts/`, `data/`, `resources/`, `tests/`, `tools/`, `documentation/` e `backups/`.
- 50 fotos de personagens em `assets/characters/`, uma por classe do GDD, no padrão `Personagem - Classe.jpg`.
- 4 molduras de raridade (raro, épico, lendário e mítico) em `assets/UI/molduras/`, com prévias em `documentation/systems/molduras/`.
- Nome e classe impressos no rodapé das fotos foram ocultados (originais em `backups/emergency/characters_originais/`); o card mostra nome e classe em rótulo próprio.
- Sprites fatiados em `assets/environment/` (árvores, objetos e castelos) e `assets/tilesets/` (terreno); catálogo em `scripts/core/catalogo_sprites.gd`.
- Galeria de sprites em `scenes/main/main.tscn`; fábrica de `Sprite2D` em `scripts/utilities/fabrica_sprite.gd`; card com moldura em `scripts/systems/moldura_personagem.gd`.
- Simuladores de regras em `tests/unit/`.

## [0.3.0] — 2026-12-17

- GDD com 50 classes, raridades, atributos e regras de batalha (item 7.1).
- Simuladores `loot-test.mjs` e `nft-battle-test.mjs`.

## [0.2.0] — 2026-12-16

- Regras de loot, combinação de tokens, gacha e NFTs no GDD.

## [0.1.0] — 2026-12-16

- Versão inicial do GDD.
