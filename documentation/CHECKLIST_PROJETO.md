# Checklist do projeto

Marque `[x]` so quando a entrega existir e a checagem passar.

## A. Analise do projeto (estado verificado em 17/12/2026)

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


## Etapa 1 - Fundacao e arquitetura

- **Agente 001 - Arquiteto-chefe**
  - [ ] Escrever a arquitetura em camadas: mundo, regras, UI e servidor.
  - [ ] Definir a fronteira entre regras puras (testaveis) e nos de cena.
  - [ ] Registrar decisoes (ADRs) das escolhas principais.
- **Agente 002 - Padrao GDScript**
  - [ ] Escrever guia: tipagem estatica, nomes em pt-BR, tamanho de funcoes.
  - [ ] Definir uso de `class_name`, `preload` e `RefCounted` para regras.
  - [ ] Criar modelo de pasta para scripts de regra e de cena.
- **Agente 003 - Estrutura de cenas**
  - [ ] Criar cena de boot que escolhe entre menu e jogo.
  - [ ] Definir nomes e pastas das cenas em `scenes/`.
  - [ ] Guardar a galeria atual como cena de ferramenta, fora do fluxo principal.
- **Agente 004 - Autoloads e sinais**
  - [ ] Criar autoload de estado do jogo (jogador, sessao, relogio).
  - [ ] Criar barramento de sinais (arvore cortada, castelo conquistado, token ganho).
  - [ ] Registrar autoloads no `project.godot`.
- **Agente 005 - Save e carregamento**
  - [ ] Criar `SaveManager` com salvar, carregar e apagar.
  - [ ] Versionar o formato do save e tratar arquivo ausente ou corrompido.
  - [ ] Salvar posicao, nivel, XP, madeira e castelos do jogador.
- **Agente 006 - Configuracao do projeto**
  - [ ] Trocar o nome para o do jogo e manter 1280x720 com escala.
  - [ ] Definir camadas de fisica (jogador, arvore, castelo, NPC, limite).
  - [ ] Conferir render GL Compatibility e filtro de textura.
- **Agente 007 - Controles e entrada**
  - [ ] Criar acoes: mover, interagir, atacar, inventario, mapa, menu.
  - [ ] Suportar WASD e setas, e clique do mouse.
  - [ ] Documentar as teclas para o jogador.
- **Agente 008 - Tema de UI e fontes**
  - [ ] Criar `resources/themes/tema.tres` com cores, margens e tamanhos.
  - [ ] Copiar Cinzel e EB Garamond para `assets/fonts/` e usar no tema.
  - [ ] Definir estilos de botao, painel, rotulo e barra.
- **Agente 009 - Acessibilidade e textos**
  - [ ] Criar arquivo de textos e opcoes (escala de UI, contraste, velocidade).
  - [ ] Trocar textos fixos nas telas por chaves.
  - [ ] Adicionar aviso de probabilidades e classificacao indicativa.
- **Agente 010 - Revisor de codigo**
  - [ ] Escrever checklist de revisao (tipos, erros, testes, escopo).
  - [ ] Criar script de checagem headless (import + script de teste).
  - [ ] Revisar os primeiros scripts entregues pelos outros agentes.

## Etapa 2 - Mundo e mapa

- **Agente 011 - TileSet e terreno**
  - [ ] Criar TileSet com os tiles de grama, estrada, calcada e caminho.
  - [ ] Definir colisao de cerca e limite de mapa.
  - [ ] Salvar o recurso em `resources/` e documentar os tiles.
- **Agente 012 - Gerador de mapa**
  - [ ] Gerar chao e estradas a partir de ruido e semente.
  - [ ] Carregar e descarregar chunks conforme a camera.
  - [ ] Salvar a semente no save.
- **Agente 013 - Floresta procedural**
  - [ ] Sortear arvores dos pacotes `assets/arvores_1..3` com regras de densidade.
  - [ ] Abrir clareira no spawn e ao redor do castelo do jogador.
  - [ ] Guardar cada arvore com id, tipo, posicao e se foi cortada.
- **Agente 014 - Camera e seguimento**
  - [ ] Criar camera com follow suave e zoom ajustavel.
  - [ ] Impedir a camera de sair dos limites do mapa.
  - [ ] Adicionar tremor curto ao cortar arvore ou atacar.
- **Agente 015 - Colisao e camadas**
  - [ ] Criar corpos de colisao para arvores, castelos, NPCs e limite.
  - [ ] Usar as camadas definidas na Etapa 1.
  - [ ] Desenhar a colisao em um modo de depuracao.
- **Agente 016 - Jogador e movimento**
  - [ ] Criar cena do jogador com corpo fisico e movimento.
  - [ ] Adicionar animacao simples (parado, andando) e sombra.
  - [ ] Usar foto ou sprite de personagem como aparencia.
- **Agente 017 - NPCs e bots**
  - [ ] Criar cena base de NPC com estados parado, andar e interagir.
  - [ ] Colocar NPCs na vila e no mercado.
  - [ ] Reutilizar a base para o bot defensor de castelo.
- **Agente 018 - Pontos de interesse**
  - [ ] Criar registro de pontos (spawn, castelo, vila, mercado).
  - [ ] Gerar o castelo do jogador perto do spawn.
  - [ ] Mostrar marcadores no minimapa.
- **Agente 019 - Ciclo dia e noite**
  - [ ] Criar `CanvasModulate` com curva por hora do dia.
  - [ ] Sincronizar o ciclo com o relogio de jogo.
  - [ ] Adicionar luz fraca ao redor de fogueiras e castelos.
- **Agente 020 - Desempenho do mundo**
  - [ ] Medir FPS e tempo de carga do mapa grande.
  - [ ] Ativar/desativar processos de nos fora da tela.
  - [ ] Trocar sprites distantes por desenho simplificado se precisar.

## Etapa 3 - Arvores, recursos e nivel

- **Agente 021 - Corte de arvores**
  - [ ] Detectar arvore mais proxima na acao interagir.
  - [ ] Mostrar progresso de corte e remover a arvore ao terminar.
  - [ ] Emitir sinal de arvore cortada com posicao e tipo.
- **Agente 022 - Inventario de madeira**
  - [ ] Criar inventario com madeira e outros recursos.
  - [ ] Adicionar e gastar madeira com validacao de saldo.
  - [ ] Emitir sinal quando o saldo muda.
- **Agente 023 - XP e nivel**
  - [ ] Implementar XP por arvore = 10 e R(L) = 50 x L x (L+1).
  - [ ] Implementar XP acumulado XP(L) = 50 x (L-1) x L x (L+1) / 3.
  - [ ] Subir varios niveis de uma vez e nivel sem limite maximo.
- **Agente 024 - HUD principal**
  - [ ] Criar barra de XP com nivel e proximo nivel.
  - [ ] Mostrar madeira, relogio da sessao e dica de interacao.
  - [ ] Atualizar tudo por sinais, sem consultar regras a cada quadro.
- **Agente 025 - Feedback de corte**
  - [ ] Criar particulas de folhas e toco ao cortar.
  - [ ] Criar numero flutuante de +10 XP e aviso de novo nivel.
  - [ ] Tocar som de corte e de subida de nivel.
- **Agente 026 - Respawn de arvores**
  - [ ] Definir tempo de respawn por tipo de arvore.
  - [ ] Recriar a arvore no mesmo lugar com colisao e sprite.
  - [ ] Guardar o estado no save.
- **Agente 027 - Balanceamento de nivel**
  - [ ] Simular 1.000 arvores e conferir niveis alcancados.
  - [ ] Conferir a tabela de arvores para o proximo nivel.
  - [ ] Registrar os resultados em documento.
- **Agente 028 - Testes de nivel**
  - [ ] Testar R(L), XP(L) e subida de nivel em casos de borda.
  - [ ] Testar nivel alto (1.000) sem estouro de numero.
  - [ ] Rodar os testes por linha de comando.
- **Agente 029 - Save de progresso**
  - [ ] Incluir os dados de progresso no save da Etapa 1.
  - [ ] Restaurar arvores cortadas e o tempo de respawn.
  - [ ] Testar save antigo sem os campos novos.
- **Agente 030 - Tela de progresso**
  - [ ] Mostrar nivel, XP atual, XP para o proximo e arvores restantes.
  - [ ] Mostrar efeito do nivel na velocidade de mineracao (10 x nivel).
  - [ ] Abrir e fechar com a acao de menu.

## Etapa 4 - Castelos e conquista

- **Agente 031 - Gerador de castelos**
  - [ ] Criar castelo com nome, raridade e descricao do loot.
  - [ ] Usar os sprites de castelo do catalogo.
  - [ ] Garantir que a raridade nao muda depois de criada.
- **Agente 032 - Raridades de castelo**
  - [ ] Listar as 10 raridades na ordem do GDD.
  - [ ] Definir loot minimo: token comum + tokens da raridade fixa.
  - [ ] Montar o texto de descricao do castelo.
- **Agente 033 - Bot defensor**
  - [ ] Criar bot com atributos de defesa simples.
  - [ ] Colocar o bot no castelo quando o castelo nasce.
  - [ ] Definir o que acontece quando o bot perde.
- **Agente 034 - Conquista de castelo**
  - [ ] Criar estados: livre, em conquista, em defesa, dominado.
  - [ ] Contar 30 min de defesa e so entao dar posse.
  - [ ] Proteger contra castelo vago so depois dos 30 min.
- **Agente 035 - Sessoes de 12h**
  - [ ] Criar duas sessoes de 12h por dia (10h e 22h, Brasilia).
  - [ ] No fim da sessao, expulsar donos e devolver castelos aos bots.
  - [ ] Iniciar novo ciclo de conquista.
- **Agente 036 - Relogio de jogo**
  - [ ] Criar relogio com hora atual de Brasilia.
  - [ ] Permitir acelerar o tempo em teste.
  - [ ] Emitir sinais de virada de hora e de sessao.
- **Agente 037 - Usuarios por castelo**
  - [ ] Implementar M_base por bloco de 100 usuarios e bonus por escala.
  - [ ] Implementar acumulador P e nascimento de castelos.
  - [ ] Conferir a tabela de referencia do GDD.
- **Agente 038 - Mensagens gerais**
  - [ ] Criar fila de mensagens gerais.
  - [ ] Enviar 'Drop do token (raridade) liberado' ao atingir cada marco.
  - [ ] Mostrar a mensagem no HUD por alguns segundos.
- **Agente 039 - UI do castelo**
  - [ ] Mostrar nome, raridade, descricao e loot minimo.
  - [ ] Mostrar dono, bot defensor e tempo restante de defesa ou sessao.
  - [ ] Adicionar botao de conquistar quando o jogador estiver perto.
- **Agente 040 - Testes de castelos**
  - [ ] Testar nascimento de castelos e raridade fixa.
  - [ ] Testar 30 min de defesa e virada de sessao.
  - [ ] Testar a tabela M(U) e C(U).

## Etapa 5 - Mineracao e tokens

- **Agente 041 - Pool diario de tokens**
  - [ ] Implementar a tabela de tokens por raridade (220 a 1).
  - [ ] Passar tiers bloqueados para o comum.
  - [ ] Dividir em duas sessoes de 500, alternando o token impar.
- **Agente 042 - Prova de trabalho**
  - [ ] Gerar semente aleatoria e achar nonce com SHA-256.
  - [ ] Definir dificuldade por numero de zeros.
  - [ ] Validar a senha encontrada.
- **Agente 043 - Corrida pela senha**
  - [ ] Calcular velocidade = 10 x nivel.
  - [ ] Sortear o vencedor com chance = velocidade / soma das velocidades.
  - [ ] Igualar a chance de todos a partir de 900 castelos.
- **Agente 044 - Tiers e marcos**
  - [ ] Definir marcos de 1 a 900 castelos.
  - [ ] Informar o maior tier liberado e o proximo marco.
  - [ ] Disparar mensagem geral ao liberar tier.
- **Agente 045 - Loot minimo do castelo**
  - [ ] Juntar token comum mais os tokens da raridade fixa.
  - [ ] Gerar descricao legivel do loot.
  - [ ] Atualizar quando o tier ultramitico for liberado.
- **Agente 046 - Carteira de tokens**
  - [ ] Guardar saldo por raridade.
  - [ ] Adicionar e consumir tokens com validacao.
  - [ ] Emitir sinal de mudanca de saldo.
- **Agente 047 - Bonus de NFT na mineracao**
  - [ ] Aplicar +1% a +20% de velocidade antes de 900 castelos.
  - [ ] Aplicar +5% a +15% de chance de subir um tier.
  - [ ] Com 900+ castelos, o bonus so gera ultramitico.
- **Agente 048 - Tetos diarios**
  - [ ] Limitar o bonus a 1 ultramitico por dia.
  - [ ] Repor contadores as 10h de Brasilia.
  - [ ] Exibir cota do dia no HUD.
- **Agente 049 - Tela de probabilidades**
  - [ ] Listar tokens por raridade e por sessao.
  - [ ] Mostrar chance de descoberta e bonus de NFT.
  - [ ] Mostrar cotas diarias restantes.
- **Agente 050 - Testes de mineracao**
  - [ ] Testar pool, sessoes, corrida e bonus.
  - [ ] Conferir totais de 500 e 1.000 tokens.
  - [ ] Comparar resultados com `tests/unit/loot-test.mjs`.

## Etapa 6 - NFTs, gacha e cards

- **Agente 051 - Catalogo de classes**
  - [ ] Extrair as tabelas do GDD para JSON.
  - [ ] Conferir as 50 classes e os grupos.
  - [ ] Criar funcao de consulta por nome.
- **Agente 052 - Gerador de NFT**
  - [ ] Sortear raridade (50%, 30%, 15%, 5%).
  - [ ] Sortear cada atributo de 90% a 100% do teto da raridade.
  - [ ] Gerar ID unico e impedir carta repetida.
- **Agente 053 - Atributos derivados**
  - [ ] Implementar HP, MP e chance de critico.
  - [ ] Implementar atk magico efetivo e def magica efetiva.
  - [ ] Conferir limites: HP 1.000 a 100.000, MP 1.000 a 10.000.
- **Agente 054 - Gacha**
  - [ ] Sortear classe, raridade e os dois bonus de forma independente.
  - [ ] Usar pesos 21 - b (velocidade) e 16 - b (chance).
  - [ ] Registrar o resultado do sorteio.
- **Agente 055 - Troca por NFT**
  - [ ] Trocar 5 lendarios por 1 NFT.
  - [ ] Trocar ultralendario (2), mitico (20) e ultramitico (200).
  - [ ] Aplicar tetos: 3 ultralendarios, 2 miticos, 2 ultramiticos por dia.
- **Agente 056 - Unicidade dos NFTs**
  - [ ] Guardar NFTs por ID e por assinatura de atributos.
  - [ ] Sortear de novo quando houver repeticao.
  - [ ] Listar NFTs por dono.
- **Agente 057 - Tela de colecao**
  - [ ] Montar grade com `moldura_personagem.gd`.
  - [ ] Filtrar por raridade, classe e bonus.
  - [ ] Abrir detalhe do card com atributos e bonus.
- **Agente 058 - Tela de gacha**
  - [ ] Mostrar tokens disponiveis e quantos NFTs cada troca gera.
  - [ ] Mostrar probabilidades de raridade e bonus.
  - [ ] Mostrar cotas diarias e resultado do sorteio.
- **Agente 059 - Integracao dos cards**
  - [ ] Usar `criar_card` e `criar_card_do_arquivo` para exibir o NFT.
  - [ ] Escolher a foto pela classe do NFT.
  - [ ] Mostrar raridade, nome e classe no card.
- **Agente 060 - Testes de NFT e gacha**
  - [ ] Testar faixas, formulas, unicidade e chances.
  - [ ] Testar troca e tetos diarios.
  - [ ] Conferir com `tests/unit/nft-battle-test.mjs`.

## Etapa 7 - Combinacao e economia

- **Agente 061 - Regra de combinacao**
  - [ ] Consumir 10 tokens do mesmo tier e 10 moedas.
  - [ ] Sortear sucesso com chance de 0,001% no comum, caindo 10x por tier.
  - [ ] No sucesso gerar 1 token do tier acima; na falha devolver 1 token do tier usado.
- **Agente 062 - Moedas e recarga**
  - [ ] Criar saldo de moedas.
  - [ ] Implementar recarga minima de R$ 1,00 = 10 moedas.
  - [ ] Registrar cada recarga.
- **Agente 063 - Loja de moedas**
  - [ ] Montar tela de pacotes de moedas.
  - [ ] Integrar com o sistema de moedas.
  - [ ] Deixar claro que a compra e simulada no prototipo.
- **Agente 064 - Custodia de tokens**
  - [ ] Guardar tokens em custodia no jogo.
  - [ ] Criar pedido de envio para carteira externa.
  - [ ] Mostrar saldo em custodia e enviado.
- **Agente 065 - Historico de transacoes**
  - [ ] Criar registro com data, tipo, custo e resultado.
  - [ ] Mostrar historico em tela.
  - [ ] Exportar historico em JSON.
- **Agente 066 - Anti-fraude e limites**
  - [ ] Validar saldo antes de qualquer operacao.
  - [ ] Aplicar tetos diarios e idempotencia por pedido.
  - [ ] Bloquear operacao duplicada em pouco tempo.
- **Agente 067 - Balanceamento da economia**
  - [ ] Simular custo sem falhas (1.000.000 de comuns).
  - [ ] Simular custo medio com as chances reais.
  - [ ] Registrar resultados e riscos.
- **Agente 068 - Tela de combinacao**
  - [ ] Mostrar tokens disponiveis por tier.
  - [ ] Mostrar custo (10 tokens + 10 moedas) e chance.
  - [ ] Mostrar animacao e resultado da tentativa.
- **Agente 069 - Tela da loja e custodia**
  - [ ] Mostrar moedas, tokens em custodia e pedidos de envio.
  - [ ] Avisar sobre KYC e PLD apenas na wallet.
  - [ ] Mostrar limites diarios.
- **Agente 070 - Testes de economia**
  - [ ] Testar custo e resultado da combinacao.
  - [ ] Testar recarga minima e saldo.
  - [ ] Testar tetos e idempotencia.

## Etapa 8 - Batalha e personagens

- **Agente 071 - Motor de batalha**
  - [ ] Sortear quem ataca primeiro e alternar turnos.
  - [ ] Terminar quando o HP zera ou em 50.000 turnos.
  - [ ] No limite de turnos, vencer quem tem maior fracao de HP.
- **Agente 072 - Dano e defesa**
  - [ ] Dano = maior(1; arredondar(ataque x 1.000 / (1.000 + defesa))).
  - [ ] Ataque magico custa 100 de MP.
  - [ ] Usar magia quando ha MP e o dano magico e maior ou igual ao fisico.
- **Agente 073 - Critico e sorte**
  - [ ] Calcular critico = 0,1% + (sor - 100) x 99,9 / 900.
  - [ ] Multiplicar o dano por 1,5 no critico.
  - [ ] Registrar critico no log da batalha.
- **Agente 074 - IA de bot**
  - [ ] Usar a mesma regra de escolha de ataque do jogador.
  - [ ] Adicionar variacao simples por classe.
  - [ ] Garantir que o bot nunca trave a batalha.
- **Agente 075 - Simulador de batalha**
  - [ ] Gerar 200 NFTs (50 classes x 4 raridades).
  - [ ] Rodar 19.900 batalhas e somar vitorias por classe e raridade.
  - [ ] Comparar com `tests/unit/nft-battle-test.mjs`.
- **Agente 076 - Arena e tela de duelo**
  - [ ] Mostrar os dois cards com barras de HP e MP.
  - [ ] Mostrar log de turnos e dano.
  - [ ] Mostrar vencedor e recompensa.
- **Agente 077 - Animacoes e efeitos**
  - [ ] Criar efeito visual para ataque fisico e magico.
  - [ ] Mostrar numero de dano e destaque de critico.
  - [ ] Adicionar sons de ataque e vitoria.
- **Agente 078 - Ranking e recompensas**
  - [ ] Guardar vitorias e derrotas por NFT.
  - [ ] Montar ranking por classe e raridade.
  - [ ] Definir recompensa simples de arena.
- **Agente 079 - Balanceamento de classes**
  - [ ] Medir taxa de vitoria por classe e raridade.
  - [ ] Apontar classes muito fortes ou fracas.
  - [ ] Registrar recomendacoes sem mudar o GDD.
- **Agente 080 - Testes de batalha**
  - [ ] Testar dano, critico, MP e limite de turnos.
  - [ ] Testar empate por fracao de HP.
  - [ ] Testar que a batalha e deterministica com semente.

## Etapa 9 - Servidor e MMO

- **Agente 081 - Arquitetura do servidor**
  - [ ] Comparar opcoes (Node proprio, Supabase, Convex) e escolher uma.
  - [ ] Definir protocolo: HTTP para acoes e WebSocket para tempo real.
  - [ ] Registrar a decisao em ADR.
- **Agente 082 - Contas e carteira**
  - [ ] Criar conta unica por hash de carteira.
  - [ ] Vincular carteira sem pedir chave privada nem frase semente.
  - [ ] Criar sessao com token de acesso.
- **Agente 083 - Banco de dados**
  - [ ] Escrever esquema com chaves e indices.
  - [ ] Criar migracoes versionadas.
  - [ ] Criar dados iniciais de configuracao (tiers, classes).
- **Agente 084 - API do jogo**
  - [ ] Endpoints de login, estado do jogador e mapa.
  - [ ] Endpoints de corte, conquista, mineracao, gacha e combinacao.
  - [ ] Respostas com erro claro e codigo HTTP correto.
- **Agente 085 - Tempo real e mapa**
  - [ ] Enviar posicao e eventos por WebSocket.
  - [ ] Mostrar outros jogadores e castelos no mapa.
  - [ ] Tratar entrada e saida de jogadores.
- **Agente 086 - Regras no servidor**
  - [ ] Portar regras de nivel, castelos, tokens, NFTs e economia.
  - [ ] Validar distancia, tempo, saldo e posse no servidor.
  - [ ] Rejeitar acoes fora das regras.
- **Agente 087 - Seguranca e LGPD**
  - [ ] Aplicar rate limit, validacao de entrada e HTTPS.
  - [ ] Coletar so o necessario e documentar a base legal.
  - [ ] Criar rotina de exclusao de dados do jogador.
- **Agente 088 - Filas e sessoes**
  - [ ] Criar tarefas agendadas para inicio e fim de sessao.
  - [ ] Entregar tokens do pool e disparar mensagens gerais.
  - [ ] Repor tetos diarios as 10h.
- **Agente 089 - Deploy e observabilidade**
  - [ ] Criar configuracao de deploy e variaveis de ambiente.
  - [ ] Adicionar logs estruturados e metricas basicas.
  - [ ] Documentar como publicar e voltar atras.
- **Agente 090 - Testes de integracao**
  - [ ] Testar login, corte, conquista, mineracao e troca ponta a ponta.
  - [ ] Testar dois jogadores no mesmo castelo.
  - [ ] Rodar os testes em um comando.

## Etapa 10 - Blockchain, legal e lancamento

- **Agente 091 - Integracao com blockchain**
  - [ ] Conectar carteira externa so para leitura de endereco e assinatura.
  - [ ] Preparar envio de tokens e NFTs para a carteira.
  - [ ] Tratar falha de rede e taxa sem perder saldo.
- **Agente 092 - Custodia e saque**
  - [ ] Criar pedido de saque com confirmacao.
  - [ ] Debitar custodia so depois de confirmar o envio.
  - [ ] Registrar comprovante e historico.
- **Agente 093 - KYC e PLD da wallet**
  - [ ] Documentar que o jogo nao faz KYC nem guarda identificacao.
  - [ ] Exibir aviso de KYC/PLD no vinculo da carteira.
  - [ ] Definir limites de saque por conta.
- **Agente 094 - Conformidade legal**
  - [ ] Revisar ECA Digital, Marco dos Games, PSAV, CVM e CDC.
  - [ ] Listar riscos de custodia, venda entre jogadores e gacha.
  - [ ] Indicar o que precisa de advogado antes do lancamento.
- **Agente 095 - Textos legais e probabilidades**
  - [ ] Criar termos de uso e politica de privacidade.
  - [ ] Publicar todas as probabilidades do jogo em tela propria.
  - [ ] Informar que o jogo nao promete lucro.
- **Agente 096 - Classificacao indicativa**
  - [ ] Definir faixa etaria e justificativa.
  - [ ] Adicionar aviso de compras e de sorteio no jogo.
  - [ ] Bloquear compra por menor de idade.
- **Agente 097 - Audio e trilha**
  - [ ] Escolher e organizar musicas em `assets/audio/music/`.
  - [ ] Organizar sons de corte, batalha, UI e vitoria.
  - [ ] Criar controle de volume e mudo.
- **Agente 098 - Polimento visual e UX**
  - [ ] Revisar contraste, alinhamento e textos.
  - [ ] Adicionar transicoes e estados de carregamento.
  - [ ] Conferir o jogo em 1280x720 e 1920x1080.
- **Agente 099 - Jogabilidade e regressao**
  - [ ] Escrever roteiro do primeiro acesso ate a primeira conquista.
  - [ ] Criar testes de regressao das regras do GDD.
  - [ ] Rodar tudo antes de cada versao.
- **Agente 100 - Documentacao e CI**
  - [ ] Atualizar README com como rodar o jogo e os testes.
  - [ ] Criar CI: import headless, testes GDScript e testes Node.
  - [ ] Atualizar CHANGELOG a cada versao.

## B. Definicao de pronto do projeto

- [ ] Jogo abre pelo menu, entra no mundo e salva o progresso.
- [ ] Regras do GDD conferem com os testes unitarios.
- [ ] Servidor valida todas as regras e o cliente so exibe.
- [ ] Probabilidades e textos legais publicados no jogo.
- [ ] Testes unitarios, de integracao e de regressao passam no CI.


## C. Build 1 (17/12/2026)

- [x] Export templates 4.4.1 instalados.
- [x] Preset Linux criado (`export_presets.cfg`).
- [x] Build gerado: `builds/linux/Ideia.x86_64` (269 MB, ELF 64-bit).
- [x] Executável responde `--version` (4.4.1.stable).
- [ ] Testar abertura da build em ambiente com display.
- [ ] Gerar build Web/Windows se necessário.
