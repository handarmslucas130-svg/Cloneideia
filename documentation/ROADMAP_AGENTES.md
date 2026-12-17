# Roadmap por etapas

Projeto: MMORPG de castelos com blockchain (GDD em `README.md`), feito em Godot 4.4.

Ordem: cada etapa depende da anterior. Agentes de uma etapa rodam em rodadas de ate 6 subagentes.

## Etapa 1 - Fundacao e arquitetura

Criar a base do jogo em Godot 4.4: padroes de codigo, cenas, estado global, save/load, controles, tema de UI, acessibilidade e revisao.

**Skills:** 10 agentes (`agente-001` a `agente-010`).

| Agente | Objetivo |
|---|---|
| [001 Arquiteto-chefe](agente-001-arquiteto-chefe/SKILL.md) | Define a arquitetura geral do jogo e registra as decisoes. |
| [002 Padrao GDScript](agente-002-padroes-gdscript/SKILL.md) | Define o guia de estilo e tipagem do codigo GDScript. |
| [003 Estrutura de cenas](agente-003-estrutura-de-cenas/SKILL.md) | Organiza as cenas e define a cena de boot do jogo. |
| [004 Autoloads e sinais](agente-004-autoloads-e-sinais/SKILL.md) | Cria o estado global e o barramento de eventos do jogo. |
| [005 Save e carregamento](agente-005-save-e-carregamento/SKILL.md) | Implementa save/load local em JSON na pasta `user://`. |
| [006 Configuracao do projeto](agente-006-configuracao-do-projeto/SKILL.md) | Ajusta `project.godot` para o jogo: nome, janela, camadas de fisica e render. |
| [007 Controles e entrada](agente-007-controles-e-input/SKILL.md) | Define o mapa de acoes e o tratamento de teclado e mouse. |
| [008 Tema de UI e fontes](agente-008-ui-tema-e-fontes/SKILL.md) | Cria o tema visual global usando as cores das molduras e fontes do projeto. |
| [009 Acessibilidade e textos](agente-009-acessibilidade-e-localizacao/SKILL.md) | Centraliza textos em pt-BR e adiciona opcoes basicas de acessibilidade. |
| [010 Revisor de codigo](agente-010-revisor-de-codigo/SKILL.md) | Define o padrao de revisao e checagem antes de aceitar cada entrega. |

**Critério de aceite da etapa:** Um projeto Godot limpo, com padroes documentados, cena de boot, save funcionando e revisao de codigo definida.

## Etapa 2 - Mundo e mapa

Montar o mundo 2D visto de cima: tiles, gerador de mapa, floresta procedural, jogador, camera, colisao, NPCs, pontos de interesse e ciclo de luz.

**Skills:** 10 agentes (`agente-011` a `agente-020`).

| Agente | Objetivo |
|---|---|
| [011 TileSet e terreno](agente-011-tileset-e-terreno/SKILL.md) | Monta o TileSet a partir dos sprites de terreno do catalogo. |
| [012 Gerador de mapa](agente-012-gerador-de-mapa/SKILL.md) | Gera o mapa grande por codigo, em pedacos (chunks), com semente. |
| [013 Floresta procedural](agente-013-floresta-procedural/SKILL.md) | Distribui arvores do catalogo pelo mapa e abre espaco para o novo jogador. |
| [014 Camera e seguimento](agente-014-camera-e-seguimento/SKILL.md) | Faz a camera seguir o jogador com suavidade e limites. |
| [015 Colisao e camadas](agente-015-colisao-e-camadas/SKILL.md) | Configura as camadas de fisica e a colisao de arvores, castelos, agua e borda. |
| [016 Jogador e movimento](agente-016-jogador-movimento/SKILL.md) | Cria o personagem jogavel com movimento em 8 direcoes e animacao. |
| [017 NPCs e bots](agente-017-npcs-e-bots/SKILL.md) | Cria NPCs e bots que vagam pelo mundo e podem defender castelos. |
| [018 Pontos de interesse](agente-018-pontos-de-interesse/SKILL.md) | Define spawn, castelos, vila e mercado como pontos do mapa. |
| [019 Ciclo dia e noite](agente-019-ciclo-dia-e-noite/SKILL.md) | Adiciona iluminacao e cor do ambiente por horario. |
| [020 Desempenho do mundo](agente-020-desempenho-do-mundo/SKILL.md) | Mede e melhora o custo de desenhar o mapa e as arvores. |

**Critério de aceite da etapa:** O jogador anda em um mapa gerado por codigo, com tiles, arvores, castelo e NPCs, sem travamentos.

## Etapa 3 - Arvores, recursos e nivel

Implementar o corte de arvores, a madeira, o XP e o nivel com a formula do GDD, o HUD, o feedback, o respawn, o save e os testes.

**Skills:** 10 agentes (`agente-021` a `agente-030`).

| Agente | Objetivo |
|---|---|
| [021 Corte de arvores](agente-021-corte-de-arvores/SKILL.md) | Cria a interacao de cortar arvore com tempo de corte. |
| [022 Inventario de madeira](agente-022-inventario-de-madeira/SKILL.md) | Guarda a madeira e os recursos do jogador. |
| [023 XP e nivel](agente-023-xp-e-nivel/SKILL.md) | Implementa a formula de XP e nivel do GDD. |
| [024 HUD principal](agente-024-hud-principal/SKILL.md) | Cria o HUD com nivel, XP, madeira, relogio e objetivo atual. |
| [025 Feedback de corte](agente-025-feedback-de-corte/SKILL.md) | Adiciona efeitos, som e numeros flutuantes ao cortar arvore e subir de nivel. |
| [026 Respawn de arvores](agente-026-respawn-de-arvores/SKILL.md) | Faz arvores cortadas crescerem de novo depois de um tempo. |
| [027 Balanceamento de nivel](agente-027-balanceamento-de-nivel/SKILL.md) | Confere a progressao de nivel e o custo em arvores contra o GDD. |
| [028 Testes de nivel](agente-028-testes-de-nivel/SKILL.md) | Escreve testes unitarios GDScript para XP, nivel e madeira. |
| [029 Save de progresso](agente-029-save-de-progresso/SKILL.md) | Salva e restaura nivel, XP, madeira e arvores cortadas. |
| [030 Tela de progresso](agente-030-tela-de-progresso/SKILL.md) | Cria a tela de status do personagem com nivel e proximo nivel. |

**Critério de aceite da etapa:** Cortar arvore da madeira e 10 XP; o nivel sobe pela formula R(L) = 50 x L x (L+1); HUD e save refletem isso.

## Etapa 4 - Castelos e conquista

Implementar castelos por usuario, raridade fixa, bot defensor, conquista com 30 min de defesa, sessoes de 12h, relogio, mensagens gerais, UI e testes.

**Skills:** 10 agentes (`agente-031` a `agente-040`).

| Agente | Objetivo |
|---|---|
| [031 Gerador de castelos](agente-031-gerador-de-castelos/SKILL.md) | Gera castelos com nome, raridade fixa e descricao do loot. |
| [032 Raridades de castelo](agente-032-raridades-de-castelo/SKILL.md) | Define as 10 raridades e o loot minimo de cada castelo. |
| [033 Bot defensor](agente-033-bot-defensor/SKILL.md) | Cria o bot que defende o castelo com custo 0 em madeira. |
| [034 Conquista de castelo](agente-034-conquista-de-castelo/SKILL.md) | Implementa o fluxo de conquista e os 30 min de defesa. |
| [035 Sessoes de 12h](agente-035-sessoes-de-12h/SKILL.md) | Implementa as sessoes de 10h e 22h e a expulsao no fim da sessao. |
| [036 Relogio de jogo](agente-036-relogio-do-servidor/SKILL.md) | Cria o relogio de jogo com hora de Brasilia e tempo acelerado para teste. |
| [037 Usuarios por castelo](agente-037-regra-de-usuarios-por-castelo/SKILL.md) | Implementa M(U), o acumulador P e a quantidade de castelos C(U). |
| [038 Mensagens gerais](agente-038-mensagens-gerais/SKILL.md) | Cria o aviso global de liberacao de raridade. |
| [039 UI do castelo](agente-039-ui-do-castelo/SKILL.md) | Cria a tela do castelo com dono, raridade, loot e tempo. |
| [040 Testes de castelos](agente-040-testes-de-castelos/SKILL.md) | Escreve testes para castelos, conquista, sessoes e regra de usuarios. |

**Critério de aceite da etapa:** O jogador conquista castelos, defende por 30 min, fica dono ate o fim da sessao de 12h e ve o loot do castelo.

## Etapa 5 - Mineracao e tokens

Implementar o pool diario de 1.000 tokens, a prova de trabalho, a corrida pela senha, os tiers por marco, o loot minimo, a carteira, os bonus de NFT, os tetos e a tela de probabilidades.

**Skills:** 10 agentes (`agente-041` a `agente-050`).

| Agente | Objetivo |
|---|---|
| [041 Pool diario de tokens](agente-041-pool-diario-de-tokens/SKILL.md) | Monta o pool de 1.000 tokens por dia e as duas sessoes de 500. |
| [042 Prova de trabalho](agente-042-prova-de-trabalho/SKILL.md) | Cria a senha do token por hash com prova de trabalho. |
| [043 Corrida pela senha](agente-043-corrida-pela-senha/SKILL.md) | Define o vencedor do token pela velocidade de mineracao. |
| [044 Tiers e marcos](agente-044-tiers-e-marcos/SKILL.md) | Controla a liberacao das 10 raridades por marco de 100 castelos. |
| [045 Loot minimo do castelo](agente-045-loot-minimo-do-castelo/SKILL.md) | Calcula o loot minimo e o texto de descricao do castelo. |
| [046 Carteira de tokens](agente-046-inventario-de-tokens/SKILL.md) | Cria a carteira interna de tokens do jogador. |
| [047 Bonus de NFT na mineracao](agente-047-bonus-de-nft-na-mineracao/SKILL.md) | Aplica os bonus do NFT na velocidade e no tier acima. |
| [048 Tetos diarios](agente-048-tetos-diarios-de-mineracao/SKILL.md) | Controla os tetos diarios e a reposicao as 10h. |
| [049 Tela de probabilidades](agente-049-tela-de-probabilidades/SKILL.md) | Mostra o pool do dia, as chances e os tetos. |
| [050 Testes de mineracao](agente-050-testes-de-mineracao/SKILL.md) | Porta os testes de loot para GDScript e cruza com o simulador JS. |

**Critério de aceite da etapa:** O pool diario fecha 1.000 tokens (500 por sessao), o vencedor sai pela velocidade (10 x nivel) e o jogador ve as probabilidades.

## Etapa 6 - NFTs, gacha e cards

Implementar as 50 classes, as 4 raridades, os atributos, o gacha, a troca de tokens por NFTs, os tetos, a unicidade, as telas e os testes.

**Skills:** 10 agentes (`agente-051` a `agente-060`).

| Agente | Objetivo |
|---|---|
| [051 Catalogo de classes](agente-051-catalogo-de-classes/SKILL.md) | Guarda as 50 classes e os 7 atributos base em arquivo de dados. |
| [052 Gerador de NFT](agente-052-gerador-de-nft/SKILL.md) | Gera NFTs com raridade, atributos e ID unico. |
| [053 Atributos derivados](agente-053-atributos-derivados/SKILL.md) | Calcula HP, MP, critico, ataque magico efetivo e defesa magica efetiva. |
| [054 Gacha](agente-054-gacha/SKILL.md) | Implementa o sorteio de NFT com as probabilidades publicadas. |
| [055 Troca por NFT](agente-055-troca-de-tokens-por-nft/SKILL.md) | Implementa a troca de tokens por NFTs com tetos diarios. |
| [056 Unicidade dos NFTs](agente-056-unicidade-dos-nfts/SKILL.md) | Mantem o registro de NFTs e impede cartas iguais. |
| [057 Tela de colecao](agente-057-tela-de-colecao/SKILL.md) | Mostra os NFTs do jogador em grade de cards com filtros. |
| [058 Tela de gacha](agente-058-tela-de-gacha/SKILL.md) | Cria a tela de troca e sorteio com probabilidades visiveis. |
| [059 Integracao dos cards](agente-059-integracao-dos-cards/SKILL.md) | Liga o NFT ao card visual existente. |
| [060 Testes de NFT e gacha](agente-060-testes-de-nft-e-gacha/SKILL.md) | Porta os testes de NFT e batalha para GDScript e testa gacha e troca. |

**Critério de aceite da etapa:** Cada NFT tem classe, raridade, 7 atributos unicos e bonus; o gacha segue as chances publicadas e os tetos diarios.

## Etapa 7 - Combinacao e economia

Implementar a combinacao de 10 tokens + 10 moedas, as moedas de recarga, a loja, a custodia, o historico, os limites, o balanceamento e os testes.

**Skills:** 10 agentes (`agente-061` a `agente-070`).

| Agente | Objetivo |
|---|---|
| [061 Regra de combinacao](agente-061-regra-de-combinacao/SKILL.md) | Implementa a combinacao de 10 tokens do mesmo tier por 10 moedas. |
| [062 Moedas e recarga](agente-062-moedas-e-recarga/SKILL.md) | Cria a moeda do jogo e a recarga minima de R$ 1,00 por 10 moedas. |
| [063 Loja de moedas](agente-063-loja-de-moedas/SKILL.md) | Cria a loja market que vende moedas ao jogador. |
| [064 Custodia de tokens](agente-064-custodia-de-tokens/SKILL.md) | Implementa a custodia dos tokens e o pedido de envio para carteira. |
| [065 Historico de transacoes](agente-065-historico-de-transacoes/SKILL.md) | Registra combinacoes, trocas, recargas e envios. |
| [066 Anti-fraude e limites](agente-066-anti-fraude-e-limites/SKILL.md) | Valida saldo, tetos e operacoes repetidas. |
| [067 Balanceamento da economia](agente-067-economia-e-balanceamento/SKILL.md) | Simula o custo para chegar ao lendario e o efeito das falhas. |
| [068 Tela de combinacao](agente-068-tela-de-combinacao/SKILL.md) | Cria a tela de combinar tokens com chance visivel. |
| [069 Tela da loja e custodia](agente-069-tela-da-loja/SKILL.md) | Junta loja de moedas e custodia em uma tela so. |
| [070 Testes de economia](agente-070-testes-de-economia/SKILL.md) | Escreve testes de combinacao, moedas, custodia e tetos. |

**Critério de aceite da etapa:** O jogador combina 10 tokens do mesmo tier por 10 moedas, com chance publicada; moedas vem da loja; tokens ficam em custodia.

## Etapa 8 - Batalha e personagens

Implementar o duelo 1 contra 1 por turnos, dano, critico, MP, IA, simulacao em massa, arena, efeitos, ranking, balanceamento e testes.

**Skills:** 10 agentes (`agente-071` a `agente-080`).

| Agente | Objetivo |
|---|---|
| [071 Motor de batalha](agente-071-motor-de-batalha/SKILL.md) | Cria o duelo 1 contra 1 por turnos. |
| [072 Dano e defesa](agente-072-dano-e-defesa/SKILL.md) | Implementa a formula de dano fisico e magico e o custo de MP. |
| [073 Critico e sorte](agente-073-critico-e-sorte/SKILL.md) | Aplica a chance de critico do atributo sor. |
| [074 IA de bot](agente-074-ia-de-bot/SKILL.md) | Cria a escolha de acao do bot em batalha. |
| [075 Simulador de batalha](agente-075-simulador-de-batalha-no-jogo/SKILL.md) | Roda todos contra todos dentro do jogo para medir balanceamento. |
| [076 Arena e tela de duelo](agente-076-arena-tela-de-duelo/SKILL.md) | Cria a tela de batalha com HP, MP, log e resultado. |
| [077 Animacoes e efeitos](agente-077-animacoes-e-efeitos/SKILL.md) | Adiciona animacao de ataque, dano e critico na arena. |
| [078 Ranking e recompensas](agente-078-ranking-e-recompensas/SKILL.md) | Cria ranking de arena e recompensas por vitoria. |
| [079 Balanceamento de classes](agente-079-balanceamento-de-classes/SKILL.md) | Analisa as 50 classes e as 4 raridades e aponta distorcoes. |
| [080 Testes de batalha](agente-080-testes-de-batalha/SKILL.md) | Escreve testes unitarios do motor de batalha. |

**Critério de aceite da etapa:** Dois NFTs duelam por turnos com as formulas do GDD; a arena mostra HP, MP, log e resultado; os testes batem com o simulador JS.

## Etapa 9 - Servidor e MMO

Criar o servidor autoritativo: contas por hash de carteira, banco de dados, API, tempo real, regras no servidor, seguranca e LGPD, sessoes, deploy e testes de integracao.

**Skills:** 10 agentes (`agente-081` a `agente-090`).

| Agente | Objetivo |
|---|---|
| [081 Arquitetura do servidor](agente-081-arquitetura-do-servidor/SKILL.md) | Escolhe a tecnologia do servidor e desenha a comunicacao com o Godot. |
| [082 Contas e carteira](agente-082-contas-e-carteira/SKILL.md) | Cria conta por hash de carteira sem pedir chave privada. |
| [083 Banco de dados](agente-083-banco-de-dados/SKILL.md) | Modela e cria o banco de usuarios, castelos, tokens, NFTs e sessoes. |
| [084 API do jogo](agente-084-api-de-jogo/SKILL.md) | Cria os endpoints de estado, corte de arvore, conquista, mineracao e trocas. |
| [085 Tempo real e mapa](agente-085-tempo-real-e-mapa-compartilhado/SKILL.md) | Sincroniza jogadores, arvores e castelos em tempo real. |
| [086 Regras no servidor](agente-086-regras-no-servidor/SKILL.md) | Move as regras do GDD para o servidor e valida toda acao. |
| [087 Seguranca e LGPD](agente-087-seguranca-e-lgpd/SKILL.md) | Protege a API e trata a hash como dado pessoal. |
| [088 Filas e sessoes](agente-088-filas-e-sessoes/SKILL.md) | Automatiza sessoes de 10h e 22h, entrega de tokens e mensagens gerais. |
| [089 Deploy e observabilidade](agente-089-deploy-e-observabilidade/SKILL.md) | Prepara hospedagem, logs e metricas do servidor. |
| [090 Testes de integracao](agente-090-testes-de-integracao/SKILL.md) | Testa o fluxo completo do cliente com o servidor. |

**Critério de aceite da etapa:** O servidor guarda contas, castelos, tokens e NFTs, valida todas as regras e sincroniza o mapa entre jogadores.

## Etapa 10 - Blockchain, legal e lancamento

Integrar carteira e envio de tokens, KYC/PLD da wallet, conformidade legal, textos e probabilidades, classificacao, audio, polimento, testes de regressao e CI.

**Skills:** 10 agentes (`agente-091` a `agente-100`).

| Agente | Objetivo |
|---|---|
| [091 Integracao com blockchain](agente-091-integracao-com-blockchain/SKILL.md) | Le a carteira do jogador e prepara o envio de tokens e NFTs. |
| [092 Custodia e saque](agente-092-custodia-e-saque/SKILL.md) | Implementa o saque de tokens e NFTs para a carteira externa. |
| [093 KYC e PLD da wallet](agente-093-kyc-e-pld-da-wallet/SKILL.md) | Define o fluxo de KYC e PLD apenas na carteira externa. |
| [094 Conformidade legal](agente-094-conformidade-legal/SKILL.md) | Revisa riscos legais do GDD e registra o que fazer antes de publicar. |
| [095 Textos legais e probabilidades](agente-095-textos-legais-e-probabilidades/SKILL.md) | Escreve termos, politica de privacidade e pagina de probabilidades. |
| [096 Classificacao indicativa](agente-096-classificacao-indicativa/SKILL.md) | Define a faixa etaria e os avisos de uso. |
| [097 Audio e trilha](agente-097-audio-e-trilha/SKILL.md) | Adiciona musica e efeitos sonoros ao jogo. |
| [098 Polimento visual e UX](agente-098-polimento-visual-e-ux/SKILL.md) | Revisa menus, HUD, transicoes e feedback de todas as telas. |
| [099 Jogabilidade e regressao](agente-099-testes-de-jogabilidade-e-regressao/SKILL.md) | Cria roteiro de teste manual e testes de regressao. |
| [100 Documentacao e CI](agente-100-documentacao-e-ci/SKILL.md) | Organiza README, CHANGELOG e integracao continua. |

**Critério de aceite da etapa:** O jogador envia tokens e NFTs para a carteira, o jogo publica probabilidades e textos legais, e o projeto tem CI e regressao.

