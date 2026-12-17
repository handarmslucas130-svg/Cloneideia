# Ideia — GDD (Documento de Design)

MMORPG de mapa aberto com tema de blockchain. Cada jogador tem uma hash (endereço da carteira), ganha um castelo perto do spawn e minera tokens de raridade. O objetivo é conquistar castelos.

> Status: regras principais fechadas. Sem pendências. Simuladores: `tests/unit/loot-test.mjs` (loot e NFTs) e `tests/unit/nft-battle-test.mjs` (classes, raridades e batalha dos NFTs).

## 1. Jogador e hash

- A hash do jogador é o endereço da carteira dele. É única e pública.
- O jogador só conquista castelos. A mineração e o envio de tokens acontecem no servidor.
- Como a hash é dado pessoal (LGPD), o jogo deve coletar só o necessário e nunca pedir a chave privada.

## 2. Mundo e árvores

- Mapa imenso, coberto por árvores geradas por código (não modelos únicos).
- Ao criar um usuário novo, uma árvore é removida para abrir espaço para o jogador e o castelo dele.
- O jogador corta árvores para chegar ao castelo. Assim, ele sobe de nível.

## 3. Sistema de nível

Regra escolhida: escala de RPG com custo crescente.

- Toda árvore dá **10 XP**, em qualquer nível.
- XP para ir do nível `L` ao `L+1`: `R(L) = 50 × L × (L+1)`.
- Árvores para subir de nível: `R(L) / 10 = 5 × L × (L+1)`.
- XP acumulado para chegar ao nível `L`: `XP(L) = 50 × (L−1) × L × (L+1) / 3`.

| Nível | XP para o próximo | Árvores para o próximo | XP acumulado no nível |
|------:|------------------:|-----------------------:|----------------------:|
| 1 | 100 | 10 | 0 |
| 2 | 300 | 30 | 100 |
| 3 | 600 | 60 | 400 |
| 4 | 1.000 | 100 | 1.000 |
| 5 | 1.500 | 150 | 2.000 |
| 10 | 5.500 | 550 | 16.500 |
| 20 | 21.000 | 2.100 | 131.300 |
| 50 | 127.500 | 12.750 | 2.082.500 |

- O nível não tem limite máximo (infinito).

Efeito do nível: define a velocidade de mineração (item 6.2). O nível não muda o XP por árvore e não tem outros efeitos.

## 4. Castelos

- Começa com um bot defensor. O bot não tem custo em madeira (custo 0).
- O jogador colhe madeira para subir de nível e dominar o castelo.
- Depois de dominar, tem **30 min** para defender.
- Passado esse tempo, vira dono e fica com o castelo até o fim da sessão de 12h iniciada às 10h ou às 22h.
- Todos os castelos têm o mesmo formato. Mudam só o **nome**, a **raridade** e a **descrição**, que mostra quais tokens podem ser minerados ali (o loot do castelo).
- A raridade do castelo é **fixa** no nascimento. Ela define o loot disponível (os tokens que podem ser minerados ali).
- A **chance de descobrir a senha** de um token vem da velocidade de mineração do dono, que vem do nível do personagem (item 6.2).
- Quando o ultramítico é liberado (900º castelo), todos os castelos liberam o loot de todas as raridades e a chance de descoberta fica igual para todos (não depende mais do nível).
- Proteção contra castelo vago: só vale depois dos 30 min de defesa. Quando a sessão de 12h encerra, todos os jogadores que ocuparam castelos são expulsos e bots assumem o lugar. Aí começa um novo ciclo de conquista.

## 5. Quantidade de castelos (gatilho por usuários)

Cada usuário novo gera um castelo até o 100º. A partir do 101º, cada castelo novo custa `M` usuários.

- Guarde um acumulador `P` de "usuários por castelo". Cada usuário novo soma 1,0 em `P`.
- Quando `P ≥ M` para o próximo castelo, o castelo nasce e `P` perde `M`.
- Resultado: com `M = 1,2`, um castelo pode nascer com 1 usuário (sobra 0,8) e o próximo com 2. Com `M = 2,1`, cada castelo leva 2 ou 3 usuários.

### 5.1 Multiplicador base `M_base`

| Usuários | Bloco | `M_base` |
|---|---:|---:|
| 1–100 | 0 | 1,0 |
| 101–200 | 1 | 1,2 |
| 201–300 | 2 | 1,5 |
| 301–400 | 3 | 1,8 |
| 401–500 | 4 | 2,1 |
| 501–600 | 5 | 2,4 |
| 601–700 | 6 | 2,7 |
| 701–800 | 7 | 3,0 |
| 801–900 | 8 | 3,3 |
| 901–1.000 | 9 | 3,6 |

Depois de 1.000 usuários, o acréscimo por bloco de 100 sobe de 0,3 até 0,5:

- Bloco `j` cobre os usuários `100j+1` a `100(j+1)`.
- Para `j ≥ 10`: `M_base(j) = M_base(j−1) + min(0,5; 0,3 + 0,01 × (j−10))`.
- A partir do bloco 30, o acréscimo fica fixo em 0,5 por bloco de 100.

### 5.2 Bônus por rompimento de escala (cumulativo)

| Usuários | Bônus | Bônus acumulado |
|---:|---:|---:|
| 1.000 | +0,3 | +0,3 |
| 10.000 | +0,5 | +0,8 |
| 100.000 | +0,8 | +1,6 |
| 1.000.000 | +1,0 | +2,6 |
| 10.000.000 | +1,2 | +3,8 |
| 100.000.000 | +1,5 | +5,3 |
| 1.000.000.000 | +1,8 | +7,1 |

### 5.3 Fórmula final

`M(U) = M_base(U) + Bônus(U)`

Exemplo: em 1.000 usuários, `M = 3,6 + 0,3 = 3,9`. Em 1.100 usuários, `M = 3,9 + 0,3 = 4,2`.

Valor total de castelos: `C(U) = 100 + (número de castelos gerados pelo acumulador do 101º em diante)`.

Tabela de referência (calculada com a regra do acumulador):

| Usuários | Castelos | `M` no ponto |
|---:|---:|---:|
| 100 | 100 | 1,00 |
| 200 | 183 | 1,20 |
| 500 | 352 | 2,10 |
| 1.000 | 522 | 3,90 |
| 2.000 | 702 | 7,35 |
| 10.000 | 1.079 | 47,30 |
| 100.000 | 1.547 | 498,10 |
| 1.000.000 | 2.007 | 4.999,10 |

Não há limite máximo de usuários.

## 6. Raridades e mineração

10 raridades, da mais comum à mais rara:

comum › incomum › raro › ultrararo › épico › ultraépico › lendário › ultralendário › mítico › ultramítico

Há **duas regras independentes**:

1. Usuários → quantidade de castelos (item 5).
2. Quantidade existente de castelos → raridade do token liberada (tier).

A raridade liberada depende da quantidade global de castelos existentes. A cada marco de 100 castelos, uma nova raridade é desbloqueada:

### 6.1 Loot dos castelos

- São liberados sempre 1.000 tokens por dia, restaurados a cada 24h. Token não entregue não passa para o dia seguinte.
- O dia tem duas sessões de conquista de castelos de **12h** cada: a primeira começa às 10h e a segunda às 22h (horário de Brasília). Cada sessão usa 500 tokens.
- Cada token tem uma **senha** (enigma de hash com prova de trabalho, semelhante ao Bitcoin). Os castelos conquistados tentam descobrir a mesma senha ao mesmo tempo. O castelo que descobre primeiro fica com o token.
- O castelo recebe quantos tokens conseguir descobrir na sessão. Não há limite de tokens por castelo.
- Se houver mais castelos que tokens na sessão, os tokens acabam e os castelos restantes ficam sem token.
- Os tiers do token são liberados pela quantidade de castelos: a cada 100 castelos, um novo tier (comum, incomum, raro, ultrararo, épico, ultraépico, lendário, ultralendário, mítico, ultramítico).
- O pool do dia tem 1.000 tokens com a composição fixa da tabela do item 6.2 (do comum ao ultramítico). Tokens de tiers ainda bloqueados passam para o tier comum, para o dia fechar sempre 1.000. O tier só é liberado quando a quantidade de castelos atinge o marco dele.
- A sessão usa metade de cada tier. Quando a quantidade de um tier é ímpar, o token extra alterna entre as duas sessões. Cada sessão fecha 500.

- O loot disponível é dividido entre os castelos conquistados.
- Cada castelo tem um **loot mínimo** confirmado: o token comum, mais os tokens da raridade fixa dele. A descrição do castelo mostra a lista.
- Todo jogador recebe **1 token comum por dia**, fora do pool de 1.000 dos castelos.
- Quando o ultramítico é liberado (900º castelo), todos os castelos liberam todas as raridades e a chance de descoberta fica igual para todos.

### 6.2 Velocidade de mineração e chance de descoberta

- A raridade do token (tier) vem só da quantidade de castelos (item 6.1).
- A chance de um castelo descobrir a senha primeiro vem da **velocidade de mineração** dele.
- A velocidade de mineração vem do **nível do personagem**. Nível maior = mais tentativas de hash por segundo = mais chance de descobrir a senha primeiro.
- Regra confirmada: `velocidade = 10 × nível` hashes por segundo. O fator 10 não muda a proporção entre jogadores; só define a escala.
- A partir de 900 castelos, a chance de descoberta fica igual para todos e não depende mais do nível.
- Todos os castelos tentam a mesma senha. A chance de um castelo é: `velocidade dele ÷ soma das velocidades dos castelos que estão tentando`. Exemplo: dois castelos de nível 1 e um de nível 10 → chances 1/12, 1/12 e 10/12.
- Composição do pool diário de 1.000 tokens (tabela definida pelo dono do jogo):

| Raridade | Liberada a partir de | Tokens por dia | Tokens por sessão |
|---|---:|---:|---:|
| comum | 1 | 220 | 110 |
| incomum | 100 | 198 | 99 |
| raro | 200 | 176 | 88 |
| ultrararo | 300 | 154 | 77 |
| épico | 400 | 132 | 66 |
| ultraépico | 500 | 110 | 55 |
| lendário | 600 | 4 | 2 |
| ultralendário | 700 | 3 | 2 e 1 |
| mítico | 800 | 2 | 1 |
| ultramítico | 900 | 1 | 1 |
| **Total** | | **1.000** | **500** |

- Soma dos tiers: 1.000 por dia. Os tiers raros (lendário até ultramítico) somam 10 tokens por dia (1 + 2 + 3 + 4). Do comum ao ultraépico, cada tier tem 22 tokens a menos que o anterior.

- Ao atingir cada marco, o jogo envia uma **mensagem geral** para todos os jogadores: "Drop do token (raridade) liberado".
- Os tokens ficam em custódia no jogo. O jogador decide quando enviar para a sua carteira (item 8).

As probabilidades devem ser publicadas e visíveis no jogo.


### 6.3 Combinação de tokens

- O jogador pode combinar tokens para gerar um token de tier melhor.
- Cada tentativa consome **10 tokens** do mesmo tier e **10 moedas**.
- Moedas: a moeda de recarga custa no mínimo **R$ 1,00** e dá **10 moedas**. Cada combinação gasta 10 moedas.
- Se der certo, sai 1 token do tier acima. Se falhar, volta 1 token do tier usado na combinação.
- A chance é extremamente baixa e cai a cada tier. No comum, 0,001% (1 em 100.000). A cada tier acima, acrescenta-se um zero à esquerda do 1:

| Combinação | Chance | Aproximado |
|---|---:|---:|
| comum → incomum | 0,001% | 1 em 100.000 |
| incomum → raro | 0,0001% | 1 em 1.000.000 |
| raro → ultrararo | 0,00001% | 1 em 10.000.000 |
| ultrararo → épico | 0,000001% | 1 em 100.000.000 |
| épico → ultraépico | 0,0000001% | 1 em 1.000.000.000 |
| ultraépico → lendário | 0,00000001% | 1 em 10.000.000.000 |
| lendário → ultralendário | 0,000000001% | 1 em 100.000.000.000 |
| ultralendário → mítico | 0,0000000001% | 1 em 1.000.000.000.000 |
| mítico → ultramítico | 0,00000000001% | 1 em 10.000.000.000.000 |

- O ultramítico é o tier mais alto e não combina.
- O custo é pago em **moedas** compradas na loja market (item 8).

Custo para chegar ao lendário (sem contar falhas):

| Etapa | Consome | Gera | Custo em tokens comuns |
|---|---|---|---:|
| comum → incomum | 10 comuns | 1 incomum | 10 |
| incomum → raro | 10 incomuns | 1 raro | 100 |
| raro → ultrararo | 10 raros | 1 ultrararo | 1.000 |
| ultrararo → épico | 10 ultrararos | 1 épico | 10.000 |
| épico → ultraépico | 10 épicos | 1 ultraépico | 100.000 |
| ultraépico → lendário | 10 ultraépicos | 1 lendário | 1.000.000 |

- Total: **1.000.000 tokens comuns** (ou 10 lendários = 1 ultralendário, e assim por diante), se todas as tentativas derem certo. Os tokens intermediários já estão dentro desse total.
- Com as chances reais, o gasto é muito maior: no comum (1 em 100.000), cada incomum gasta em média cerca de 900.000 comuns (9 tokens perdidos por falha × 100.000 tentativas).
- Cada tentativa também gasta 10 moedas.

## 7. NFTs e gacha

- Tokens podem ser trocados por itens NFT.
- Só o **token lendário** pode ser trocado por item NFT.
- Custo fechado: **5 tokens lendários** por item NFT (1 gacha).
- Tokens de tiers superiores ao lendário também trocam por NFTs. A conta segue a regra de combinação do item 6.3 (10 tokens de um tier = 1 token do tier acima): cada tier vale 10 vezes o anterior em lendários, e cada 5 lendários valem 1 NFT.

| Token trocado | Vale em lendários | NFTs recebidos (gacha) |
|---|---:|---:|
| 5 lendários | 5 | 1 NFT |
| 1 ultralendário | 10 | 2 NFTs |
| 1 mítico | 100 | 20 NFTs |
| 1 ultramítico | 1.000 | 200 NFTs |

- A troca consome os tokens e não gasta moedas. Cada NFT recebido é um sorteio (gacha) independente, com as probabilidades das tabelas abaixo.
- Menos de 5 lendários não trocam sozinhos; é preciso juntar 5.
- Exemplo: 10 lendários viram 2 NFTs direto. Combinar os 10 lendários em 1 ultralendário gasta 10 moedas, tem chance de 1 em 100 bilhões e também gera 2 NFTs, então a troca direta é sempre melhor.
- **Tetos diários**, repostos às 10h (horário de Brasília):
  - **Bônus de chance:** no máximo **1 conversão em ultramítico por dia** pelo bônus, sempre que o tier gerado for o ultramítico (a partir de 800 castelos). O contador aparece no jogo.
  - **Troca dos tiers acima do lendário:** no máximo **3 ultralendários (6 NFTs), 2 míticos (40 NFTs) e 2 ultramíticos (400 NFTs)** por dia. Os lendários não têm teto além da regra de 5 por NFT.
  - Acima do teto, o token fica guardado e entra na troca do próximo dia. O jogo mostra a cota do dia.
- Teto total: **446 NFTs por dia** (2 × 200 + 2 × 20 + 3 × 2). Sem os tetos, o teste com 25% dos castelos com NFT gera cerca de 5.400 a 7.600 NFTs por dia só pelo bônus.
- Os tetos protegem a venda de moedas: as moedas só são gastas na combinação (item 6.3). Com a oferta de NFTs limitada e previsível, os tokens de tier alto mantêm valor, o jogador continua querendo combinar e comprar tokens, e a troca não cobra moedas.
- Cada item NFT é um personagem com classe, raridade e atributos únicos (item 7.1). Ele dá dois bônus ao dono:
  1. **Velocidade de mineração:** +1% a +20% sobre a velocidade do personagem (que cresce sem limite com o nível).
  2. **Chance de token acima do liberado:** +5% a +15% de chance de ganhar um token do tier imediatamente acima do liberado no castelo.
- Exemplo: com 100 castelos, o castelo libera só o comum. Com um NFT, o dono passa a ter 5% a 15% de chance de receber 1 incomum quando o loot seria comum.
- A partir de 900 castelos (todas as raridades liberadas), o segundo bônus só aumenta a chance de obter 1 token ultramítico. A chance de descoberta base continua igual para todos.
- Quanto mais perto de 20% o bônus de velocidade, mais raro é o NFT. O bônus de 20% é o mais raro. Os dois bônus são sorteados de forma separada e independente em cada NFT (tabelas abaixo).

Probabilidades do gacha (item exigido pelo CDC art. 37):

**Bônus de velocidade de mineração**

| Bônus | Chance |
|---:|---:|
| +1% | 9,5% |
| +2% | 9,0% |
| +3% | 8,6% |
| +4% | 8,1% |
| +5% | 7,6% |
| +6% | 7,1% |
| +7% | 6,7% |
| +8% | 6,2% |
| +9% | 5,7% |
| +10% | 5,2% |
| +11% | 4,8% |
| +12% | 4,3% |
| +13% | 3,8% |
| +14% | 3,3% |
| +15% | 2,9% |
| +16% | 2,4% |
| +17% | 1,9% |
| +18% | 1,4% |
| +19% | 1,0% |
| +20% | 0,5% |
| **Total** | **100,0%** |

**Bônus de chance de token acima do liberado**

| Bônus | Chance |
|---:|---:|
| +5% | 16,7% |
| +6% | 15,2% |
| +7% | 13,6% |
| +8% | 12,1% |
| +9% | 10,6% |
| +10% | 9,1% |
| +11% | 7,6% |
| +12% | 6,1% |
| +13% | 4,5% |
| +14% | 3,0% |
| +15% | 1,5% |
| **Total** | **100,0%** |

- Regra: cada +1% de bônus tem peso linear decrescente. No bônus de velocidade, o peso de `b` é `21 − b`; no de chance, o peso de `b` é `16 − b`. Os valores estão em décimos de porcento (soma 1.000).
- Chance de um NFT com os dois bônus máximos (+20% e +15%): 0,5% × 1,5% = 0,0075% (cerca de 1 em 13.333).
- A troca é aleatória: o item NFT sai em **gacha** (sorteio). Publicar as probabilidades de cada bônus (CDC art. 37).
- Todos os NFTs podem ser vendidos.

### 7.1 Classes, raridades e atributos do NFT

Cada NFT é um personagem de batalha com uma **classe** (50 classes), uma **raridade** (4 níveis de especialidade) e 6 atributos (7 valores). `atk` e `def` são divididos em duas metades: física e mágica.

| Raridade | Especialidade | Fração dos atributos base | Chance no gacha | Faixa de cada atributo |
|---|---|---:|---:|---:|
| raro | inicial | 25% | 50% | 113–250 |
| épico | avançada | 50% | 30% | 225–500 |
| lendário | especializada | 75% | 15% | 338–750 |
| mítico | suprema | 100% | 5% | 450–1000 |

- Cada atributo da carta é `base da classe × fração da raridade`, com um sorteio individual entre **90% e 100% desse teto** (inteiro, sem passar do teto). Exemplo: atributo base 800 no raro tem teto 200 e sorteia de 180 a 200; no épico tem teto 400 e sorteia de 360 a 400.
- Por isso, cartas da mesma classe e da mesma raridade têm valores diferentes. Cada NFT tem um ID único; se o sorteio repetir classe, raridade e os 7 atributos de outra carta, o sistema sorteia de novo.
- A classe define o perfil dos atributos base (valor máximo, em 100%, na especialidade suprema). As tabelas abaixo mostram os 7 valores base de cada classe: `atk` físico (`atkF`), `atk` mágico (`atkM`), `def` física (`defF`), `def` mágica (`defM`), `INT`, `mag` e `sor`.

**Classes de combate físico**

| Classe | atkF | atkM | defF | defM | INT | mag | sor |
|---|---:|---:|---:|---:|---:|---:|---:|
| Guerreiro | 950 | 550 | 900 | 850 | 550 | 850 | 750 |
| Berserker | 1000 | 500 | 850 | 800 | 500 | 800 | 850 |
| Paladino | 850 | 650 | 900 | 850 | 650 | 850 | 700 |
| Cavaleiro | 800 | 650 | 900 | 900 | 550 | 850 | 650 |
| Gladiador | 1000 | 500 | 850 | 800 | 500 | 800 | 800 |
| Espadachim | 950 | 500 | 850 | 800 | 550 | 800 | 900 |
| Lanceiro | 950 | 500 | 850 | 800 | 500 | 800 | 750 |
| Bárbaro | 1000 | 500 | 850 | 700 | 500 | 700 | 900 |
| Monge | 900 | 700 | 850 | 850 | 700 | 850 | 750 |
| Guardião | 700 | 500 | 1000 | 950 | 500 | 950 | 550 |

**Classes de agilidade e furtividade**

| Classe | atkF | atkM | defF | defM | INT | mag | sor |
|---|---:|---:|---:|---:|---:|---:|---:|
| Assassino | 1000 | 500 | 750 | 800 | 500 | 800 | 1000 |
| Ladrão | 900 | 500 | 850 | 800 | 550 | 800 | 900 |
| Ninja | 950 | 650 | 800 | 850 | 650 | 850 | 900 |
| Arqueiro | 950 | 500 | 850 | 800 | 500 | 800 | 950 |
| Atirador | 1000 | 500 | 800 | 750 | 500 | 750 | 1000 |
| Caçador | 900 | 600 | 850 | 800 | 550 | 800 | 850 |
| Duelista | 900 | 500 | 900 | 800 | 500 | 800 | 900 |
| Acrobata | 900 | 500 | 850 | 850 | 500 | 850 | 950 |

**Classes mágicas**

| Classe | atkF | atkM | defF | defM | INT | mag | sor |
|---|---:|---:|---:|---:|---:|---:|---:|
| Mago | 550 | 950 | 650 | 950 | 950 | 900 | 800 |
| Arquimago | 550 | 1000 | 650 | 950 | 1000 | 950 | 800 |
| Piromante | 650 | 1000 | 700 | 900 | 950 | 900 | 750 |
| Criomante | 550 | 950 | 700 | 950 | 900 | 900 | 750 |
| Eletromante | 600 | 1000 | 650 | 900 | 950 | 900 | 850 |
| Geomante | 650 | 900 | 850 | 900 | 850 | 850 | 650 |
| Hidromante | 550 | 950 | 700 | 900 | 900 | 950 | 750 |
| Necromante | 650 | 950 | 700 | 900 | 900 | 900 | 750 |
| Ilusionista | 700 | 950 | 650 | 900 | 900 | 850 | 950 |
| Cronomante | 600 | 950 | 650 | 900 | 950 | 900 | 850 |

**Classes de suporte e restauração**

| Classe | atkF | atkM | defF | defM | INT | mag | sor |
|---|---:|---:|---:|---:|---:|---:|---:|
| Sacerdote | 600 | 950 | 700 | 950 | 900 | 1000 | 750 |
| Clérigo | 700 | 900 | 850 | 900 | 750 | 900 | 700 |
| Druida | 750 | 850 | 800 | 900 | 850 | 900 | 800 |
| Bardo | 700 | 900 | 750 | 850 | 850 | 900 | 850 |
| Oráculo | 600 | 950 | 700 | 900 | 950 | 950 | 900 |
| Alquimista | 650 | 900 | 750 | 900 | 900 | 950 | 750 |
| Xamã | 600 | 950 | 700 | 900 | 900 | 950 | 850 |

**Classes de invocação e controle**

| Classe | atkF | atkM | defF | defM | INT | mag | sor |
|---|---:|---:|---:|---:|---:|---:|---:|
| Invocador | 600 | 1000 | 700 | 900 | 950 | 950 | 750 |
| Domador | 750 | 900 | 750 | 850 | 850 | 900 | 850 |
| Espiritualista | 600 | 950 | 700 | 900 | 900 | 950 | 800 |
| Demonologista | 700 | 950 | 750 | 900 | 950 | 950 | 800 |
| Marionetista | 650 | 900 | 750 | 850 | 850 | 900 | 850 |
| Engenheiro Arcano | 750 | 900 | 800 | 850 | 850 | 850 | 700 |
| Conjurador | 650 | 950 | 750 | 900 | 950 | 950 | 800 |

**Classes especiais e híbridas**

| Classe | atkF | atkM | defF | defM | INT | mag | sor |
|---|---:|---:|---:|---:|---:|---:|---:|
| Cavaleiro Arcano | 900 | 800 | 850 | 800 | 850 | 800 | 750 |
| Ceifador | 950 | 750 | 800 | 850 | 750 | 800 | 850 |
| Espadachim Mágico | 950 | 800 | 800 | 800 | 800 | 750 | 850 |
| Caçador de Dragões | 1000 | 600 | 850 | 800 | 600 | 800 | 750 |
| Vampiro | 900 | 800 | 800 | 850 | 800 | 850 | 800 |
| Manipulador de Sombras | 900 | 800 | 800 | 800 | 750 | 800 | 900 |
| Transcendente | 850 | 800 | 850 | 850 | 800 | 850 | 800 |
| Soberano | 850 | 850 | 800 | 800 | 800 | 800 | 750 |

Atributos e efeitos (os mesmos para todas as classes e raridades):

| Atributo | Faixa geral | Efeito |
|---|---:|---|
| `atk` físico | 100–1000 | poder do ataque físico |
| `atk` mágico | 100–1000 | poder do ataque mágico (antes do bônus de INT) |
| `def` física | 100–1000 | reduz o dano do ataque físico |
| `def` mágica | 100–1000 | reduz o dano do ataque mágico (antes do bônus de mag) |
| `INT` | 100–1000 | aumenta o ataque mágico: `atk mágico efetivo = atk mágico × (1 + INT ÷ 1.000)` (até +100%) |
| `mag` | 100–1000 | define o MP e aumenta a defesa mágica: `def mágica efetiva = def mágica × (1 + mag ÷ 1.000)` (até +100%) |
| `sor` | 100–1000 | define a chance de crítico: `0,1% + (sor − 100) × 99,9 ÷ 900` (0,1% a 100%) |

Valores derivados:

- **HP** (1.000 a 100.000): `1.000 + ((def física + def mágica) ÷ 2 − 100) × 110`. Quanto maior a defesa, maior o HP.
- **MP** (1.000 a 10.000): `1.000 + (mag − 100) × 10`. Quanto maior a magia, maior o MP.
- **Crítico**: usa a chance de crítico do `sor`. Um crítico causa **1,5 × o dano** (status de crítico).
- **`crit`** mostrado no NFT é a chance de crítico resultante do `sor`.

Regras de batalha (duelo 1 contra 1, por turnos):

- Os dois começam com HP e MP cheios. Quem ataca primeiro é sorteado; os turnos se alternam.
- Dano base: `maior(1; arredondar(ataque × 1.000 ÷ (1.000 + defesa)))`. O ataque físico usa `atk` físico contra `def` física; o ataque mágico usa o `atk` mágico efetivo contra a `def` mágica efetiva.
- O ataque mágico custa **100 de MP**. O NFT usa o ataque mágico quando tem MP e o dano mágico é maior ou igual ao físico; senão, usa o físico.
- Cada ataque rola a chance de crítico do atacante. No crítico, o dano é multiplicado por 1,5.
- A batalha termina quando o HP de um NFT chega a 0. Se passar de 50.000 turnos, vence quem tiver a maior fração de HP restante.

Teste: `node tests/unit/nft-battle-test.mjs` gera 200 NFTs (um de cada classe × raridade = 50 × 4), roda todos contra todos (19.900 batalhas) e mostra o efeito de raridade, classe e atributos. A semente é opcional: `node tests/unit/nft-battle-test.mjs 2026`.

## 8. Loja virtual

- Modelo confirmado: **custódia**. O jogo guarda os tokens; o jogador decide quando enviar para a sua carteira.
- O jogador escolhe o preço do token e vende pelo valor que quiser.
- A loja market vende **moedas** ao jogador. As moedas pagam o custo da combinação de tokens (item 6.3).
- KYC e PLD: a identificação do cliente (KYC) e a prevenção à lavagem de dinheiro (PLD) serão exigidas **apenas na wallet** (carteira externa do jogador). No jogo, o jogador só vincula a wallet; o jogo não faz KYC nem guarda dados de identificação.
- Riscos a tratar antes de construir:
  - Guardar tokens de terceiros e intermediar vendas ainda pode enquadrar o jogo como prestadora de serviços de ativos virtuais (Resolução BCB 520/2025). Confirmar com advogado se o KYC da wallet basta.
  - Preço livre entre jogadores pode atrair fiscalização da CVM e questões de consumidor.
  - Alternativa mais segura: loja só com custódia mínima, saque direto para a carteira e limites claros.

## 9. Regras e riscos legais (Brasil)

- **ECA Digital (Lei 15.211/2025, art. 20; Decreto 12.880/2026, art. 23):** proíbe caixa de recompensa paga em jogos com acesso provável por menores. A mineração hoje é gratuita, então não se aplica. Não vender pacotes com aleatoriedade.
- **Marco Legal dos Games (Lei 14.852/2024):** exclui jogo com aposta e prêmio em ativos reais ou virtuais, ou resultado aleatório. A chave é haver aposta ou pagamento. Token com valor real na loja aumenta o risco. A MP 1.394/2026 proíbe apostas de quota fixa.
- **PSAV (Resolução BCB 520/2025, vigente desde 2/fev/2026):** custodiar tokens e intermediar venda exige autorização e PLD/KYC. Alternativa: envio direto para a carteira do usuário.
- **CVM (Parecer de Orientação 40/2022):** token de utilidade sem promessa de rendimento tem risco menor. Não prometer lucro.
- **Impostos:** pessoa física é isenta até R$ 35 mil/mês em vendas de cripto; acima, 15%–22,5% sobre o ganho de capital (DARF). DeCripto desde jul/2026 para operações fora de exchange brasileira acima de R$ 35 mil/mês (IN RFB 2.291/2025). Bens e direitos no grupo 08 se custo ≥ R$ 5 mil.
- **Consumidor (CDC art. 37):** publicar probabilidades. Ter classificação indicativa.
- **Gacha de NFT:** trocar token lendário (com valor real) por NFT sorteável aumenta o risco. Publicar as probabilidades e não deixar menor pagar pela troca. NFT vendável pode ser visto como ativo financeiro; ter cuidado com promessas de lucro.

## 10. Pendências

Confirmado: tiers bloqueados passam para o comum; loot mínimo é o token comum; nível infinito; velocidade = `10 × nível`; custo em madeira do bot defensor = 0; no 900º castelo a chance base fica igual para todos e o bônus de chance do NFT só vale para o ultramítico; loja em custódia, com envio decidido pelo jogador; KYC e PLD só na wallet, e o jogo só vincula a wallet; recompensa diária de 1 token comum por jogador; duas sessões de 12h (10h e 22h) e o dono fica com o castelo até o fim da sessão; combinação de 10 tokens + 10 moedas por tentativa, com chance de 0,001% no comum e um zero a mais por tier; NFTs em gacha com +1% a +20% de velocidade e +5% a +15% de chance de token acima do liberado, e todos vendáveis; troca por NFT: 5 lendários = 1, 1 ultralendário = 2, 1 mítico = 20, 1 ultramítico = 200; tetos diários: bônus gera no máximo 1 ultramítico por dia, e a troca aceita no máximo 3 ultralendários, 2 míticos e 2 ultramíticos por dia (até 446 NFTs por dia); cada NFT tem atk (físico e mágico), def (física e mágica), INT, mag e sor (100–1000), com HP 1.000–100.000 pela defesa, MP 1.000–10.000 pela magia, atk mágico aumentado por INT, def mágica aumentada por mag e chance de crítico de 0,1%–100% pelo sor (crítico = 1,5 × o dano); cada NFT tem uma das 50 classes e uma raridade de personagem (raro = inicial, 25%; épico = avançada, 50%; lendário = especializada, 75%; mítico = suprema, 100% dos atributos base da classe), com sorteio individual de 90%–100% do teto para garantir cartas únicas; batalha 1 contra 1 por turnos, com ataque mágico custando 100 de MP.

Ainda em aberto: nenhuma pendência.

---

## Como rodar e compilar

### Requisitos

- Godot 4.4.1
- Node.js (para os simuladores em `tests/unit/`)

### Rodar no editor

1. Abra o projeto no Godot (`project.godot`).
2. Execute a cena principal (`scenes/main/boot.tscn`).

### Checagem headless

```bash
bash tools/quality/checar.sh
```

### Simuladores

```bash
node tests/unit/loot-test.mjs
node tests/unit/nft-battle-test.mjs
```

### Builds

- Linux: `builds/linux/Ideia.x86_64`
- Android: `builds/android/Ideia.apk`

Gerar build Linux:

```bash
godot --headless --path . --export-release "Linux" builds/linux/Ideia.x86_64
```

Gerar build Android (requer Android SDK e JDK 17 configurados):

```bash
godot --headless --path . --export-debug "Android" builds/android/Ideia.apk
```
