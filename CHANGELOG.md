# CHANGELOG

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
