// Teste do loot: 1.000 tokens por dia (500 por sessão, às 10h e às 22h).
// Regras testadas (README.md):
// 1. O pool é sempre 1.000 tokens por dia. Tokens de tiers bloqueados passam para o comum.
// 2. A chance de descobrir a senha vem da velocidade do castelo: 10 × nível.
//    A partir de 900 castelos, a chance base fica igual para todos.
// 3. 25% dos castelos têm dono com NFT: +1% a +20% de velocidade (só antes de 900
//    castelos) e +5% a +15% de chance de o token ganho virar o tier acima do maior
//    tier liberado (com 900+ castelos, o tier acima é o ultramítico).
// 4. O sorteio dos bônus segue as tabelas do README: peso 21 − b (velocidade, 1..20)
//    e peso 16 − b (chance, 5..15).
// 5. Tetos diários: o bônus gera no máximo 1 ultramítico por dia; a troca aceita
//    no máximo 3 ultralendários, 2 míticos e 2 ultramíticos por dia (446 NFTs).
//
// Uso: node loot-test.mjs [castelos] [nivel_max]
// Para caber em 10 s, a prova de trabalho usa 2 zeros no hash.

import { createHash, randomBytes } from 'node:crypto';
import { performance } from 'node:perf_hooks';

const TOKENS_SESSAO = 500;
const SESSOES = ['10h', '22h'];
const TOKENS_DIA = TOKENS_SESSAO * SESSOES.length;
const CASTELOS = Number(process.argv[2] ?? 250);
const NIVEL_MAX = Number(process.argv[3] ?? 20);
const ZEROS_ALVO = '00';
const HASHES_POR_SEGUNDO = 10; // velocidade = 10 × nível
const CHANCE_IGUAL = CASTELOS >= 900; // no 900º castelo a chance base fica igual

// Composição do pool diário de 1.000 tokens.
const TIERS = [
  { nome: 'comum', marco: 1, porDia: 220 },
  { nome: 'incomum', marco: 100, porDia: 198 },
  { nome: 'raro', marco: 200, porDia: 176 },
  { nome: 'ultrararo', marco: 300, porDia: 154 },
  { nome: 'épico', marco: 400, porDia: 132 },
  { nome: 'ultraépico', marco: 500, porDia: 110 },
  { nome: 'lendário', marco: 600, porDia: 4 },
  { nome: 'ultralendário', marco: 700, porDia: 3 },
  { nome: 'mítico', marco: 800, porDia: 2 },
  { nome: 'ultramítico', marco: 900, porDia: 1 },
];

const NFT_VEL_MIN = 1;
const NFT_VEL_MAX = 20;
const NFT_CHANCE_MIN = 5;
const NFT_CHANCE_MAX = 15;
const FRACAO_CASTELOS_NFT = 0.25;
const TETO_BONUS_ULTRAMITICO = 1;
// Troca por NFT: tokens por troca, NFTs por troca e teto diário de trocas.
const TROCA_NFT = {
  lendário: { tokens: 5, nfts: 1, teto: Infinity },
  ultralendário: { tokens: 1, nfts: 2, teto: 3 },
  mítico: { tokens: 1, nfts: 20, teto: 2 },
  ultramítico: { tokens: 1, nfts: 200, teto: 2 },
};
const MAX_NFTS_DIA = 2 * 200 + 2 * 20 + 3 * 2; // 446

function sha256(txt) {
  return createHash('sha256').update(txt).digest('hex');
}

// Senha (nonce) do token por prova de trabalho.
function senhaDoToken(seed) {
  let nonce = 0;
  while (!sha256(seed + ':' + nonce).startsWith(ZEROS_ALVO)) nonce++;
  return nonce;
}

function velocidade(nivel) {
  return HASHES_POR_SEGUNDO * nivel;
}

function velocidadeComNft(nivel, bonusPct) {
  return velocidade(nivel) * (1 + bonusPct / 100);
}

// Sorteio ponderado: peso de b = pesoDe(b), total = soma dos pesos.
function sortearBonus(min, max, pesoDe, total) {
  let r = Math.floor(Math.random() * total) + 1;
  for (let b = min; b <= max; b++) {
    r -= pesoDe(b);
    if (r <= 0) return b;
  }
  return min;
}
const sortearBonusVelocidade = () => sortearBonus(NFT_VEL_MIN, NFT_VEL_MAX, (b) => 21 - b, 210);
const sortearBonusChance = () => sortearBonus(NFT_CHANCE_MIN, NFT_CHANCE_MAX, (b) => 16 - b, 66);

// Monta as duas sessões de 500 tokens a partir do pool do dia.
// Tiers bloqueados passam para o comum. Cada sessão fica com metade; quando um tier
// é ímpar, o token extra alterna entre as sessões.
function sessoesDoDia(castelos) {
  const extraComum = TIERS.filter((t) => castelos < t.marco).reduce((a, t) => a + t.porDia, 0);
  const dia = TIERS.filter((t) => castelos >= t.marco).map((t) => ({
    ...t,
    quantidade: t.porDia + (t.nome === 'comum' ? extraComum : 0),
  }));
  const sessoes = [0, 1].map(() => dia.map((t) => ({ ...t, quantidade: Math.floor(t.quantidade / 2) })));
  let k = 0;
  dia.forEach((t, i) => {
    if (t.quantidade % 2 === 1) sessoes[k++ % 2][i].quantidade++;
  });
  return sessoes.map((s) => s.filter((t) => t.quantidade > 0));
}

const inicio = performance.now();
const erros = [];
const somar = (mapa, chave, n = 1) => mapa.set(chave, (mapa.get(chave) ?? 0) + n);
const totalMapa = (mapa) => [...mapa.values()].reduce((a, n) => a + n, 0);
const resumoMapa = (mapa) => TIERS.filter((t) => mapa.has(t.nome)).map((t) => `${t.nome}:${mapa.get(t.nome)}`).join(', ');

// Castelos: nível cíclico de 1 a NIVEL_MAX; 25% deles têm NFT, espalhados uniformemente.
const qtdNft = Math.max(1, Math.round(CASTELOS * FRACAO_CASTELOS_NFT));
const idsNft = new Set(Array.from({ length: qtdNft }, (_, k) => Math.floor((k * CASTELOS) / qtdNft)));
const castelos = Array.from({ length: CASTELOS }, (_, i) => {
  const nft = idsNft.has(i);
  return {
    id: i + 1,
    nivel: 1 + (i % NIVEL_MAX),
    nft,
    bonusVel: nft ? sortearBonusVelocidade() : 0,
    bonusChance: nft ? sortearBonusChance() : 0,
    ganhos: 0,
  };
});

// Velocidade na corrida: 1 para todos com 900+ castelos; senão, 10 × nível (+ bônus do NFT).
function taxaDoCastelo(c) {
  if (CHANCE_IGUAL) return 1;
  return c.nft ? velocidadeComNft(c.nivel, c.bonusVel) : velocidade(c.nivel);
}

// Maior tier liberado e tier que o bônus de chance do NFT gera (o seguinte,
// ou o próprio ultramítico quando todas as raridades já estão liberadas).
const liberados = TIERS.filter((t) => CASTELOS >= t.marco);
const ultimoLiberado = liberados[liberados.length - 1];
const tierAcima = TIERS[Math.min(TIERS.indexOf(ultimoLiberado) + 1, TIERS.length - 1)];
const tetoBonus = tierAcima.nome === 'ultramítico' ? TETO_BONUS_ULTRAMITICO : Infinity;

// Faixas de nível para o resumo (4 faixas iguais).
const FAIXAS = 4;
const faixaDe = (nivel) => Math.min(FAIXAS - 1, Math.floor(((nivel - 1) * FAIXAS) / NIVEL_MAX));
const faixas = Array.from({ length: FAIXAS }, (_, f) => {
  const min = Math.floor((f * NIVEL_MAX) / FAIXAS) + 1;
  const max = Math.floor(((f + 1) * NIVEL_MAX) / FAIXAS);
  const membros = castelos.filter((c) => faixaDe(c.nivel) === f);
  return {
    rotulo: `${min}–${max}`,
    castelos: membros.length,
    somaTaxas: membros.reduce((a, c) => a + taxaDoCastelo(c), 0),
    ganhos: 0,
  };
});
const somaTaxasTodos = castelos.reduce((a, c) => a + taxaDoCastelo(c), 0);
const somaTaxasNft = castelos.filter((c) => c.nft).reduce((a, c) => a + taxaDoCastelo(c), 0);

let totalDia = 0;
let ganhosNft = 0;
let oportunidades = 0; // tokens de NFT que podiam subir de tier
let conversoes = 0;
let espConversoes = 0;
let varConversoes = 0;
const distReal = [new Map(), new Map()];

sessoesDoDia(CASTELOS).forEach((comp, indice) => {
  const nomeSessao = SESSOES[indice];

  for (const tier of comp) {
    for (let i = 0; i < tier.quantidade; i++) {
      const id = `${nomeSessao}-${tier.nome}-${i + 1}`;
      const seed = randomBytes(16).toString('hex');
      const senha = senhaDoToken(seed);
      if (!sha256(seed + ':' + senha).startsWith(ZEROS_ALVO)) erros.push(`senha inválida: ${id}`);

      // Corrida: tempo até achar a senha com média 1/taxa. Menor tempo leva o token.
      let vencedor = null;
      let menorTempo = Infinity;
      for (const c of castelos) {
        const tempo = -Math.log(1 - Math.random()) / taxaDoCastelo(c);
        if (tempo < menorTempo) {
          menorTempo = tempo;
          vencedor = c;
        }
      }
      vencedor.ganhos++;
      faixas[faixaDe(vencedor.nivel)].ganhos++;
      totalDia++;

      // Bônus de chance: o token ganho pelo dono do NFT pode virar o tierAcima.
      let tierFinal = tier.nome;
      if (vencedor.nft) {
        ganhosNft++;
        if (tier.nome !== tierAcima.nome) {
          oportunidades++;
          const p = vencedor.bonusChance / 100;
          espConversoes += p;
          varConversoes += p * (1 - p);
          if (conversoes < tetoBonus && Math.random() < p) {
            tierFinal = tierAcima.nome;
            conversoes++;
          }
        }
      }
      somar(distReal[indice], tierFinal);
    }
  }

  const soma = comp.reduce((a, t) => a + t.quantidade, 0);
  if (soma !== TOKENS_SESSAO) erros.push(`sessão ${nomeSessao}: ${soma} tokens (esperado ${TOKENS_SESSAO})`);
  const bloqueados = comp.filter((t) => CASTELOS < t.marco);
  if (bloqueados.length > 0) erros.push(`sessão ${nomeSessao}: tier bloqueado no pool (${bloqueados.map((t) => t.nome).join(', ')})`);
  const somaReal = totalMapa(distReal[indice]);
  if (somaReal !== TOKENS_SESSAO) erros.push(`sessão ${nomeSessao}: distribuição real com ${somaReal} tokens (esperado ${TOKENS_SESSAO})`);
  console.log(`Sessão ${nomeSessao}: ${soma} tokens`);
  console.log(`  composição com ${CASTELOS} castelos -> ${comp.map((t) => `${t.nome}:${t.quantidade}`).join(', ')}`);
  console.log(`  distribuição real (após bônus de NFT) -> ${resumoMapa(distReal[indice])}`);
  console.log(`  castelos que ganharam algo: ${castelos.filter((c) => c.ganhos > 0).length} de ${CASTELOS}`);
});

const distDia = new Map();
for (const mapa of distReal) for (const [tier, n] of mapa) somar(distDia, tier, n);
const somaDistDia = totalMapa(distDia);
if (somaDistDia !== TOKENS_DIA) erros.push(`distribuição real do dia com ${somaDistDia} tokens (esperado ${TOKENS_DIA})`);

const maior = castelos.reduce((a, c) => (c.ganhos > a.ganhos ? c : a), castelos[0]);
console.log(`Dia: ${totalDia} tokens (esperado ${TOKENS_DIA}).`);
console.log(`Distribuição real do dia (após bônus de NFT): ${resumoMapa(distDia)}.`);
console.log(`Chance de descoberta: ${CHANCE_IGUAL ? 'igual para todos (900+ castelos)' : 'pela velocidade do nível (10 × nível)'}.`);
console.log('\nDistribuição por faixa de nível:');
console.log('faixa   castelos   tokens   % dos tokens   % esperada');
for (const fa of faixas) {
  const pct = fa.ganhos / totalDia;
  const esperado = fa.somaTaxas / somaTaxasTodos;
  console.log(`${fa.rotulo.padEnd(7)} ${String(fa.castelos).padStart(8)} ${String(fa.ganhos).padStart(8)} ${((pct * 100).toFixed(1) + '%').padStart(13)} ${((esperado * 100).toFixed(1) + '%').padStart(13)}`);
  if (Math.abs(pct - esperado) > 0.05) erros.push(`faixa ${fa.rotulo} fora do esperado`);
}
console.log(`Castelo com mais tokens: #${maior.id} (nível ${maior.nivel}), ${maior.ganhos} tokens.`);

// Abaixo de 900 castelos, a faixa mais alta precisa superar a mais baixa.
if (!CHANCE_IGUAL && !(faixas[FAIXAS - 1].ganhos > faixas[0].ganhos)) {
  erros.push('faixa de nível mais alta não ganhou mais que a mais baixa');
}
if (totalDia !== TOKENS_DIA) erros.push(`total do dia ${totalDia} (esperado ${TOKENS_DIA})`);

// Resumo do NFT dentro do pool real do dia.
const nfts = castelos.filter((c) => c.nft);
const media = (campo) => (nfts.reduce((a, c) => a + c[campo], 0) / qtdNft).toFixed(1);
const shareNft = ganhosNft / totalDia;
const espShareNft = somaTaxasNft / somaTaxasTodos;
console.log('\nNFT dentro do pool real do dia:');
console.log(`  castelos com NFT: ${qtdNft} de ${CASTELOS} (${((qtdNft / CASTELOS) * 100).toFixed(1)}%), bônus médio de velocidade ${media('bonusVel')}% e de chance ${media('bonusChance')}%`);
console.log(`  tokens ganhos por donos de NFT: ${ganhosNft} de ${totalDia} (${(shareNft * 100).toFixed(1)}%, esperado ${(espShareNft * 100).toFixed(1)}%)`);
if (Math.abs(shareNft - espShareNft) > 0.05) erros.push(`NFT: fatia de tokens ${(shareNft * 100).toFixed(1)}% (esperado ${(espShareNft * 100).toFixed(1)}%)`);
console.log(`  conversões para ${tierAcima.nome}: ${conversoes} em ${oportunidades} tokens de NFT (esperado sem teto ${espConversoes.toFixed(1)}${Number.isFinite(tetoBonus) ? `, teto diário ${tetoBonus}` : ''})`);
if (Number.isFinite(tetoBonus)) {
  if (conversoes > tetoBonus) erros.push(`NFT: ${conversoes} conversões em ${tierAcima.nome} (teto ${tetoBonus})`);
} else {
  const sdConversoes = Math.sqrt(varConversoes);
  if (Math.abs(conversoes - espConversoes) > 4 * sdConversoes + 1) {
    erros.push(`NFT: ${conversoes} conversões (esperado ${espConversoes.toFixed(1)} ± ${(4 * sdConversoes + 1).toFixed(1)})`);
  }
}

// Trocas por NFT no dia, com os tetos diários (lendário sem teto além de 5 por NFT).
console.log('Trocas por NFT no dia (tetos diários):');
let nftsDia = 0;
for (const [nome, regra] of Object.entries(TROCA_NFT)) {
  const qtd = distDia.get(nome) ?? 0;
  const trocas = Math.min(Math.floor(qtd / regra.tokens), regra.teto);
  const nfts = trocas * regra.nfts;
  nftsDia += nfts;
  console.log(`  ${nome}: ${qtd} tokens -> ${trocas} troca(s) = ${nfts} NFTs`);
}
console.log(`  total: ${nftsDia} NFTs (máximo ${MAX_NFTS_DIA})`);
if (nftsDia > MAX_NFTS_DIA) erros.push(`NFT: ${nftsDia} NFTs no dia (máximo ${MAX_NFTS_DIA})`);

// Confere o sorteio dos bônus contra as tabelas do README (pesos 21 − b e 16 − b).
function testarTabelaProbabilidadesNft() {
  const N = 200000;
  const SIGMA = 4.5;
  const contVel = new Map();
  const contChance = new Map();
  for (let i = 0; i < N; i++) {
    somar(contVel, sortearBonusVelocidade());
    somar(contChance, sortearBonusChance());
  }

  const conferir = (nome, contagem, min, max, pesoDe, somaPesos) => {
    let pior = { desvio: -1, tol: 0, valor: min };
    for (const [valor] of contagem) {
      if (valor < min || valor > max) erros.push(`${nome}: valor fora da faixa (${valor})`);
    }
    for (let b = min; b <= max; b++) {
      const p = pesoDe(b) / somaPesos;
      const obs = (contagem.get(b) ?? 0) / N;
      const tol = SIGMA * Math.sqrt((p * (1 - p)) / N);
      const desvio = Math.abs(obs - p);
      if (desvio > pior.desvio) pior = { desvio, tol, valor: b };
      if (desvio > tol) {
        erros.push(`${nome}: bônus +${b}% saiu ${(obs * 100).toFixed(2)}% (esperado ${(p * 100).toFixed(2)}%, tolerância ${(tol * 100).toFixed(2)} pp)`);
      }
    }
    if (totalMapa(contagem) !== N) erros.push(`${nome}: ${totalMapa(contagem)} sorteios (esperado ${N})`);
    console.log(`  tabela ${nome} (${N} sorteios): pior desvio no +${pior.valor}% = ${(pior.desvio * 100).toFixed(2)} pp (tolerância ${(pior.tol * 100).toFixed(2)} pp)`);
  };

  conferir('velocidade 1%–20%', contVel, NFT_VEL_MIN, NFT_VEL_MAX, (b) => 21 - b, 210);
  conferir('chance 5%–15%', contChance, NFT_CHANCE_MIN, NFT_CHANCE_MAX, (b) => 16 - b, 66);
}

// Confere a fórmula da velocidade, a corrida com +20% e o tier gerado pelo bônus de chance.
function testarBonusNft() {
  console.log('\nBônus do NFT:');

  if (Math.abs(velocidadeComNft(10, NFT_VEL_MAX) - 120) > 1e-9) erros.push('NFT: velocidade com +20% errada');
  if (Math.abs(velocidadeComNft(10, NFT_VEL_MIN) - 101) > 1e-9) erros.push('NFT: velocidade com +1% errada');
  console.log(`  velocidade nível 10: sem NFT=${velocidade(10)}, +1%=${velocidadeComNft(10, NFT_VEL_MIN)}, +20%=${velocidadeComNft(10, NFT_VEL_MAX)} hashes/s`);

  testarTabelaProbabilidadesNft();

  // Corrida entre dois castelos de nível 10: um com NFT (+20%), outro sem.
  // Antes de 900 castelos: chance do NFT = 1,2 / 2,2 = 54,5%. Com 900+: 50%.
  const TRIALS = 20000;
  let vitoriasNft = 0;
  for (let i = 0; i < TRIALS; i++) {
    const taxaNft = CHANCE_IGUAL ? 1 : velocidadeComNft(10, NFT_VEL_MAX);
    const taxaSem = CHANCE_IGUAL ? 1 : velocidade(10);
    if (-Math.log(1 - Math.random()) / taxaNft < -Math.log(1 - Math.random()) / taxaSem) vitoriasNft++;
  }
  const pctNft = vitoriasNft / TRIALS;
  const espNft = CHANCE_IGUAL ? 0.5 : 1.2 / 2.2;
  console.log(`  corrida com +20% de velocidade: NFT venceu ${(pctNft * 100).toFixed(1)}% (esperado ${(espNft * 100).toFixed(1)}%)`);
  if (Math.abs(pctNft - espNft) > 0.02) erros.push(`NFT: taxa de vitória ${(pctNft * 100).toFixed(1)}% (esperado ${(espNft * 100).toFixed(1)}%)`);

  console.log(`  maior tier liberado: ${ultimoLiberado.nome}; bônus de chance gera: ${tierAcima.nome}`);
  if (CHANCE_IGUAL && tierAcima.nome !== 'ultramítico') erros.push('NFT: com 900+ castelos o bônus deveria gerar ultramítico');
  if (!CHANCE_IGUAL && TIERS.indexOf(tierAcima) !== TIERS.indexOf(ultimoLiberado) + 1) erros.push('NFT: bônus de chance não gera o tier seguinte ao liberado');
}

testarBonusNft();

const ms = Math.round(performance.now() - inicio);
if (ms > 10000) erros.push(`teste demorou ${ms} ms (limite 10.000 ms)`);
console.log(`\nTempo: ${ms} ms.`);
console.log(`Erros: ${erros.length === 0 ? 'nenhum' : erros.join('; ')}`);
process.exit(erros.length === 0 ? 0 : 1);
