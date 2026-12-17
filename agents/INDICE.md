# Indice dos 100 agentes

Cada agente tem um skill em `agents/<nome>/SKILL.md`.

| Nº | Agente | Etapa | Objetivo |
|---:|---|---|---|
| 001 | [Arquiteto-chefe](agente-001-arquiteto-chefe/SKILL.md) | 1 | Define a arquitetura geral do jogo e registra as decisoes. |
| 002 | [Padrao GDScript](agente-002-padroes-gdscript/SKILL.md) | 1 | Define o guia de estilo e tipagem do codigo GDScript. |
| 003 | [Estrutura de cenas](agente-003-estrutura-de-cenas/SKILL.md) | 1 | Organiza as cenas e define a cena de boot do jogo. |
| 004 | [Autoloads e sinais](agente-004-autoloads-e-sinais/SKILL.md) | 1 | Cria o estado global e o barramento de eventos do jogo. |
| 005 | [Save e carregamento](agente-005-save-e-carregamento/SKILL.md) | 1 | Implementa save/load local em JSON na pasta `user://`. |
| 006 | [Configuracao do projeto](agente-006-configuracao-do-projeto/SKILL.md) | 1 | Ajusta `project.godot` para o jogo: nome, janela, camadas de fisica e render. |
| 007 | [Controles e entrada](agente-007-controles-e-input/SKILL.md) | 1 | Define o mapa de acoes e o tratamento de teclado e mouse. |
| 008 | [Tema de UI e fontes](agente-008-ui-tema-e-fontes/SKILL.md) | 1 | Cria o tema visual global usando as cores das molduras e fontes do projeto. |
| 009 | [Acessibilidade e textos](agente-009-acessibilidade-e-localizacao/SKILL.md) | 1 | Centraliza textos em pt-BR e adiciona opcoes basicas de acessibilidade. |
| 010 | [Revisor de codigo](agente-010-revisor-de-codigo/SKILL.md) | 1 | Define o padrao de revisao e checagem antes de aceitar cada entrega. |
| 011 | [TileSet e terreno](agente-011-tileset-e-terreno/SKILL.md) | 2 | Monta o TileSet a partir dos sprites de terreno do catalogo. |
| 012 | [Gerador de mapa](agente-012-gerador-de-mapa/SKILL.md) | 2 | Gera o mapa grande por codigo, em pedacos (chunks), com semente. |
| 013 | [Floresta procedural](agente-013-floresta-procedural/SKILL.md) | 2 | Distribui arvores do catalogo pelo mapa e abre espaco para o novo jogador. |
| 014 | [Camera e seguimento](agente-014-camera-e-seguimento/SKILL.md) | 2 | Faz a camera seguir o jogador com suavidade e limites. |
| 015 | [Colisao e camadas](agente-015-colisao-e-camadas/SKILL.md) | 2 | Configura as camadas de fisica e a colisao de arvores, castelos, agua e borda. |
| 016 | [Jogador e movimento](agente-016-jogador-movimento/SKILL.md) | 2 | Cria o personagem jogavel com movimento em 8 direcoes e animacao. |
| 017 | [NPCs e bots](agente-017-npcs-e-bots/SKILL.md) | 2 | Cria NPCs e bots que vagam pelo mundo e podem defender castelos. |
| 018 | [Pontos de interesse](agente-018-pontos-de-interesse/SKILL.md) | 2 | Define spawn, castelos, vila e mercado como pontos do mapa. |
| 019 | [Ciclo dia e noite](agente-019-ciclo-dia-e-noite/SKILL.md) | 2 | Adiciona iluminacao e cor do ambiente por horario. |
| 020 | [Desempenho do mundo](agente-020-desempenho-do-mundo/SKILL.md) | 2 | Mede e melhora o custo de desenhar o mapa e as arvores. |
| 021 | [Corte de arvores](agente-021-corte-de-arvores/SKILL.md) | 3 | Cria a interacao de cortar arvore com tempo de corte. |
| 022 | [Inventario de madeira](agente-022-inventario-de-madeira/SKILL.md) | 3 | Guarda a madeira e os recursos do jogador. |
| 023 | [XP e nivel](agente-023-xp-e-nivel/SKILL.md) | 3 | Implementa a formula de XP e nivel do GDD. |
| 024 | [HUD principal](agente-024-hud-principal/SKILL.md) | 3 | Cria o HUD com nivel, XP, madeira, relogio e objetivo atual. |
| 025 | [Feedback de corte](agente-025-feedback-de-corte/SKILL.md) | 3 | Adiciona efeitos, som e numeros flutuantes ao cortar arvore e subir de nivel. |
| 026 | [Respawn de arvores](agente-026-respawn-de-arvores/SKILL.md) | 3 | Faz arvores cortadas crescerem de novo depois de um tempo. |
| 027 | [Balanceamento de nivel](agente-027-balanceamento-de-nivel/SKILL.md) | 3 | Confere a progressao de nivel e o custo em arvores contra o GDD. |
| 028 | [Testes de nivel](agente-028-testes-de-nivel/SKILL.md) | 3 | Escreve testes unitarios GDScript para XP, nivel e madeira. |
| 029 | [Save de progresso](agente-029-save-de-progresso/SKILL.md) | 3 | Salva e restaura nivel, XP, madeira e arvores cortadas. |
| 030 | [Tela de progresso](agente-030-tela-de-progresso/SKILL.md) | 3 | Cria a tela de status do personagem com nivel e proximo nivel. |
| 031 | [Gerador de castelos](agente-031-gerador-de-castelos/SKILL.md) | 4 | Gera castelos com nome, raridade fixa e descricao do loot. |
| 032 | [Raridades de castelo](agente-032-raridades-de-castelo/SKILL.md) | 4 | Define as 10 raridades e o loot minimo de cada castelo. |
| 033 | [Bot defensor](agente-033-bot-defensor/SKILL.md) | 4 | Cria o bot que defende o castelo com custo 0 em madeira. |
| 034 | [Conquista de castelo](agente-034-conquista-de-castelo/SKILL.md) | 4 | Implementa o fluxo de conquista e os 30 min de defesa. |
| 035 | [Sessoes de 12h](agente-035-sessoes-de-12h/SKILL.md) | 4 | Implementa as sessoes de 10h e 22h e a expulsao no fim da sessao. |
| 036 | [Relogio de jogo](agente-036-relogio-do-servidor/SKILL.md) | 4 | Cria o relogio de jogo com hora de Brasilia e tempo acelerado para teste. |
| 037 | [Usuarios por castelo](agente-037-regra-de-usuarios-por-castelo/SKILL.md) | 4 | Implementa M(U), o acumulador P e a quantidade de castelos C(U). |
| 038 | [Mensagens gerais](agente-038-mensagens-gerais/SKILL.md) | 4 | Cria o aviso global de liberacao de raridade. |
| 039 | [UI do castelo](agente-039-ui-do-castelo/SKILL.md) | 4 | Cria a tela do castelo com dono, raridade, loot e tempo. |
| 040 | [Testes de castelos](agente-040-testes-de-castelos/SKILL.md) | 4 | Escreve testes para castelos, conquista, sessoes e regra de usuarios. |
| 041 | [Pool diario de tokens](agente-041-pool-diario-de-tokens/SKILL.md) | 5 | Monta o pool de 1.000 tokens por dia e as duas sessoes de 500. |
| 042 | [Prova de trabalho](agente-042-prova-de-trabalho/SKILL.md) | 5 | Cria a senha do token por hash com prova de trabalho. |
| 043 | [Corrida pela senha](agente-043-corrida-pela-senha/SKILL.md) | 5 | Define o vencedor do token pela velocidade de mineracao. |
| 044 | [Tiers e marcos](agente-044-tiers-e-marcos/SKILL.md) | 5 | Controla a liberacao das 10 raridades por marco de 100 castelos. |
| 045 | [Loot minimo do castelo](agente-045-loot-minimo-do-castelo/SKILL.md) | 5 | Calcula o loot minimo e o texto de descricao do castelo. |
| 046 | [Carteira de tokens](agente-046-inventario-de-tokens/SKILL.md) | 5 | Cria a carteira interna de tokens do jogador. |
| 047 | [Bonus de NFT na mineracao](agente-047-bonus-de-nft-na-mineracao/SKILL.md) | 5 | Aplica os bonus do NFT na velocidade e no tier acima. |
| 048 | [Tetos diarios](agente-048-tetos-diarios-de-mineracao/SKILL.md) | 5 | Controla os tetos diarios e a reposicao as 10h. |
| 049 | [Tela de probabilidades](agente-049-tela-de-probabilidades/SKILL.md) | 5 | Mostra o pool do dia, as chances e os tetos. |
| 050 | [Testes de mineracao](agente-050-testes-de-mineracao/SKILL.md) | 5 | Porta os testes de loot para GDScript e cruza com o simulador JS. |
| 051 | [Catalogo de classes](agente-051-catalogo-de-classes/SKILL.md) | 6 | Guarda as 50 classes e os 7 atributos base em arquivo de dados. |
| 052 | [Gerador de NFT](agente-052-gerador-de-nft/SKILL.md) | 6 | Gera NFTs com raridade, atributos e ID unico. |
| 053 | [Atributos derivados](agente-053-atributos-derivados/SKILL.md) | 6 | Calcula HP, MP, critico, ataque magico efetivo e defesa magica efetiva. |
| 054 | [Gacha](agente-054-gacha/SKILL.md) | 6 | Implementa o sorteio de NFT com as probabilidades publicadas. |
| 055 | [Troca por NFT](agente-055-troca-de-tokens-por-nft/SKILL.md) | 6 | Implementa a troca de tokens por NFTs com tetos diarios. |
| 056 | [Unicidade dos NFTs](agente-056-unicidade-dos-nfts/SKILL.md) | 6 | Mantem o registro de NFTs e impede cartas iguais. |
| 057 | [Tela de colecao](agente-057-tela-de-colecao/SKILL.md) | 6 | Mostra os NFTs do jogador em grade de cards com filtros. |
| 058 | [Tela de gacha](agente-058-tela-de-gacha/SKILL.md) | 6 | Cria a tela de troca e sorteio com probabilidades visiveis. |
| 059 | [Integracao dos cards](agente-059-integracao-dos-cards/SKILL.md) | 6 | Liga o NFT ao card visual existente. |
| 060 | [Testes de NFT e gacha](agente-060-testes-de-nft-e-gacha/SKILL.md) | 6 | Porta os testes de NFT e batalha para GDScript e testa gacha e troca. |
| 061 | [Regra de combinacao](agente-061-regra-de-combinacao/SKILL.md) | 7 | Implementa a combinacao de 10 tokens do mesmo tier por 10 moedas. |
| 062 | [Moedas e recarga](agente-062-moedas-e-recarga/SKILL.md) | 7 | Cria a moeda do jogo e a recarga minima de R$ 1,00 por 10 moedas. |
| 063 | [Loja de moedas](agente-063-loja-de-moedas/SKILL.md) | 7 | Cria a loja market que vende moedas ao jogador. |
| 064 | [Custodia de tokens](agente-064-custodia-de-tokens/SKILL.md) | 7 | Implementa a custodia dos tokens e o pedido de envio para carteira. |
| 065 | [Historico de transacoes](agente-065-historico-de-transacoes/SKILL.md) | 7 | Registra combinacoes, trocas, recargas e envios. |
| 066 | [Anti-fraude e limites](agente-066-anti-fraude-e-limites/SKILL.md) | 7 | Valida saldo, tetos e operacoes repetidas. |
| 067 | [Balanceamento da economia](agente-067-economia-e-balanceamento/SKILL.md) | 7 | Simula o custo para chegar ao lendario e o efeito das falhas. |
| 068 | [Tela de combinacao](agente-068-tela-de-combinacao/SKILL.md) | 7 | Cria a tela de combinar tokens com chance visivel. |
| 069 | [Tela da loja e custodia](agente-069-tela-da-loja/SKILL.md) | 7 | Junta loja de moedas e custodia em uma tela so. |
| 070 | [Testes de economia](agente-070-testes-de-economia/SKILL.md) | 7 | Escreve testes de combinacao, moedas, custodia e tetos. |
| 071 | [Motor de batalha](agente-071-motor-de-batalha/SKILL.md) | 8 | Cria o duelo 1 contra 1 por turnos. |
| 072 | [Dano e defesa](agente-072-dano-e-defesa/SKILL.md) | 8 | Implementa a formula de dano fisico e magico e o custo de MP. |
| 073 | [Critico e sorte](agente-073-critico-e-sorte/SKILL.md) | 8 | Aplica a chance de critico do atributo sor. |
| 074 | [IA de bot](agente-074-ia-de-bot/SKILL.md) | 8 | Cria a escolha de acao do bot em batalha. |
| 075 | [Simulador de batalha](agente-075-simulador-de-batalha-no-jogo/SKILL.md) | 8 | Roda todos contra todos dentro do jogo para medir balanceamento. |
| 076 | [Arena e tela de duelo](agente-076-arena-tela-de-duelo/SKILL.md) | 8 | Cria a tela de batalha com HP, MP, log e resultado. |
| 077 | [Animacoes e efeitos](agente-077-animacoes-e-efeitos/SKILL.md) | 8 | Adiciona animacao de ataque, dano e critico na arena. |
| 078 | [Ranking e recompensas](agente-078-ranking-e-recompensas/SKILL.md) | 8 | Cria ranking de arena e recompensas por vitoria. |
| 079 | [Balanceamento de classes](agente-079-balanceamento-de-classes/SKILL.md) | 8 | Analisa as 50 classes e as 4 raridades e aponta distorcoes. |
| 080 | [Testes de batalha](agente-080-testes-de-batalha/SKILL.md) | 8 | Escreve testes unitarios do motor de batalha. |
| 081 | [Arquitetura do servidor](agente-081-arquitetura-do-servidor/SKILL.md) | 9 | Escolhe a tecnologia do servidor e desenha a comunicacao com o Godot. |
| 082 | [Contas e carteira](agente-082-contas-e-carteira/SKILL.md) | 9 | Cria conta por hash de carteira sem pedir chave privada. |
| 083 | [Banco de dados](agente-083-banco-de-dados/SKILL.md) | 9 | Modela e cria o banco de usuarios, castelos, tokens, NFTs e sessoes. |
| 084 | [API do jogo](agente-084-api-de-jogo/SKILL.md) | 9 | Cria os endpoints de estado, corte de arvore, conquista, mineracao e trocas. |
| 085 | [Tempo real e mapa](agente-085-tempo-real-e-mapa-compartilhado/SKILL.md) | 9 | Sincroniza jogadores, arvores e castelos em tempo real. |
| 086 | [Regras no servidor](agente-086-regras-no-servidor/SKILL.md) | 9 | Move as regras do GDD para o servidor e valida toda acao. |
| 087 | [Seguranca e LGPD](agente-087-seguranca-e-lgpd/SKILL.md) | 9 | Protege a API e trata a hash como dado pessoal. |
| 088 | [Filas e sessoes](agente-088-filas-e-sessoes/SKILL.md) | 9 | Automatiza sessoes de 10h e 22h, entrega de tokens e mensagens gerais. |
| 089 | [Deploy e observabilidade](agente-089-deploy-e-observabilidade/SKILL.md) | 9 | Prepara hospedagem, logs e metricas do servidor. |
| 090 | [Testes de integracao](agente-090-testes-de-integracao/SKILL.md) | 9 | Testa o fluxo completo do cliente com o servidor. |
| 091 | [Integracao com blockchain](agente-091-integracao-com-blockchain/SKILL.md) | 10 | Le a carteira do jogador e prepara o envio de tokens e NFTs. |
| 092 | [Custodia e saque](agente-092-custodia-e-saque/SKILL.md) | 10 | Implementa o saque de tokens e NFTs para a carteira externa. |
| 093 | [KYC e PLD da wallet](agente-093-kyc-e-pld-da-wallet/SKILL.md) | 10 | Define o fluxo de KYC e PLD apenas na carteira externa. |
| 094 | [Conformidade legal](agente-094-conformidade-legal/SKILL.md) | 10 | Revisa riscos legais do GDD e registra o que fazer antes de publicar. |
| 095 | [Textos legais e probabilidades](agente-095-textos-legais-e-probabilidades/SKILL.md) | 10 | Escreve termos, politica de privacidade e pagina de probabilidades. |
| 096 | [Classificacao indicativa](agente-096-classificacao-indicativa/SKILL.md) | 10 | Define a faixa etaria e os avisos de uso. |
| 097 | [Audio e trilha](agente-097-audio-e-trilha/SKILL.md) | 10 | Adiciona musica e efeitos sonoros ao jogo. |
| 098 | [Polimento visual e UX](agente-098-polimento-visual-e-ux/SKILL.md) | 10 | Revisa menus, HUD, transicoes e feedback de todas as telas. |
| 099 | [Jogabilidade e regressao](agente-099-testes-de-jogabilidade-e-regressao/SKILL.md) | 10 | Cria roteiro de teste manual e testes de regressao. |
| 100 | [Documentacao e CI](agente-100-documentacao-e-ci/SKILL.md) | 10 | Organiza README, CHANGELOG e integracao continua. |
