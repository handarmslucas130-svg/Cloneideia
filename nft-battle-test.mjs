// Teste das classes, raridades, atributos e batalhas dos NFTs (README.md, item 7.1).
// Gera 200 NFTs (50 classes × 4 raridades, um de cada) e roda todos contra todos (19.900 batalhas).
// Também confere faixas, fórmulas, unicidade e a mecânica de batalha.
//
// Uso: node nft-battle-test.mjs [semente] [personagens]
// Termina em até 10 s.

import { performance } from 'node:perf_hooks';

const SEED = Number(process.argv[2] ?? 2026);
const QTD = Number(process.argv[3] ?? 200);
const ATRIB_MIN = 100;
const ATRIB_MAX = 1000;
const HP_MIN = 1000;
const HP_MAX = 100000;
const MP_MIN = 1000;
const MP_MAX = 10000;
const CRIT_MIN = 0.1;
const CRIT_MAX = 100;
const CRIT_MULT = 1.5;
const CUSTO_MP_MAGIA = 100;
const MAX_TURNOS = 50000;
const LIMITE_MS = 10000;
const VARIACAO_MIN = 0.9; // cada atributo sorteia de 90% a 100% do teto da raridade

// Raridades dos personagens (especialidades). A chance é a do gacha.
const RARIDADES = [
  { nome: 'raro', especialidade: 'inicial', fracao: 0.25, chance: 50 },
  { nome: 'épico', especialidade: 'avançada', fracao: 0.5, chance: 30 },
  { nome: 'lendário', especialidade: 'especializada', fracao: 0.75, chance: 15 },
  { nome: 'mítico', especialidade: 'suprema', fracao: 1, chance: 5 },
];

const ATRIBUTOS_NOMES = ['atkFisico', 'atkMagico', 'defFisica', 'defMagica', 'int', 'mag', 'sor'];

// Atributos base de cada classe (valores em 100%, na especialidade suprema):
// [atk físico, atk mágico, def física, def mágica, INT, mag, sor].
const CLASSES = [
  { nome: 'Guerreiro', grupo: 'físico', base: [950, 550, 900, 850, 550, 850, 750] },
  { nome: 'Berserker', grupo: 'físico', base: [1000, 500, 850, 800, 500, 800, 850] },
  { nome: 'Paladino', grupo: 'físico', base: [850, 650, 900, 850, 650, 850, 700] },
  { nome: 'Cavaleiro', grupo: 'físico', base: [800, 650, 900, 900, 550, 850, 650] },
  { nome: 'Gladiador', grupo: 'físico', base: [1000, 500, 850, 800, 500, 800, 800] },
  { nome: 'Espadachim', grupo: 'físico', base: [950, 500, 850, 800, 550, 800, 900] },
  { nome: 'Lanceiro', grupo: 'físico', base: [950, 500, 850, 800, 500, 800, 750] },
  { nome: 'Bárbaro', grupo: 'físico', base: [1000, 500, 850, 700, 500, 700, 900] },
  { nome: 'Monge', grupo: 'físico', base: [900, 700, 850, 850, 700, 850, 750] },
  { nome: 'Guardião', grupo: 'físico', base: [700, 500, 1000, 950, 500, 950, 550] },

  { nome: 'Assassino', grupo: 'agilidade', base: [1000, 500, 750, 800, 500, 800, 1000] },
  { nome: 'Ladrão', grupo: 'agilidade', base: [900, 500, 850, 800, 550, 800, 900] },
  { nome: 'Ninja', grupo: 'agilidade', base: [950, 650, 800, 850, 650, 850, 900] },
  { nome: 'Arqueiro', grupo: 'agilidade', base: [950, 500, 850, 800, 500, 800, 950] },
  { nome: 'Atirador', grupo: 'agilidade', base: [1000, 500, 800, 750, 500, 750, 1000] },
  { nome: 'Caçador', grupo: 'agilidade', base: [900, 600, 850, 800, 550, 800, 850] },
  { nome: 'Duelista', grupo: 'agilidade', base: [900, 500, 900, 800, 500, 800, 900] },
  { nome: 'Acrobata', grupo: 'agilidade', base: [900, 500, 850, 850, 500, 850, 950] },

  { nome: 'Mago', grupo: 'mágico', base: [550, 950, 650, 950, 950, 900, 800] },
  { nome: 'Arquimago', grupo: 'mágico', base: [550, 1000, 650, 950, 1000, 950, 800] },
  { nome: 'Piromante', grupo: 'mágico', base: [650, 1000, 700, 900, 950, 900, 750] },
  { nome: 'Criomante', grupo: 'mágico', base: [550, 950, 700, 950, 900, 900, 750] },
  { nome: 'Eletromante', grupo: 'mágico', base: [600, 1000, 650, 900, 950, 900, 850] },
  { nome: 'Geomante', grupo: 'mágico', base: [650, 900, 850, 900, 850, 850, 650] },
  { nome: 'Hidromante', grupo: 'mágico', base: [550, 950, 700, 900, 900, 950, 750] },
  { nome: 'Necromante', grupo: 'mágico', base: [650, 950, 700, 900, 900, 900, 750] },
  { nome: 'Ilusionista', grupo: 'mágico', base: [700, 950, 650, 900, 900, 850, 950] },
  { nome: 'Cronomante', grupo: 'mágico', base: [600, 950, 650, 900, 950, 900, 850] },

  { nome: 'Sacerdote', grupo: 'suporte', base: [600, 950, 700, 950, 900, 1000, 750] },
  { nome: 'Clérigo', grupo: 'suporte', base: [700, 900, 850, 900, 750, 900, 700] },
  { nome: 'Druida', grupo: 'suporte', base: [750, 850, 800, 900, 850, 900, 800] },
  { nome: 'Bardo', grupo: 'suporte', base: [700, 900, 750, 850, 850, 900, 850] },
  { nome: 'Oráculo', grupo: 'suporte', base: [600, 950, 700, 900, 950, 950, 900] },
  { nome: 'Alquimista', grupo: 'suporte', base: [650, 900, 750, 900, 900, 950, 750] },
  { nome: 'Xamã', grupo: 'suporte', base: [600, 950, 700, 900, 900, 950, 850] },

  { nome: 'Invocador', grupo: 'invocação', base: [600, 1000, 700, 900, 950, 950, 750] },
  { nome: 'Domador', grupo: 'invocação', base: [750, 900, 750, 850, 850, 900, 850] },
  { nome: 'Espiritualista', grupo: 'invocação', base: [600, 950, 700, 900, 900, 950, 800] },
  { nome: 'Demonologista', grupo: 'invocação', base: [700, 950, 750, 900, 950, 950, 800] },
  { nome: 'Marionetista', grupo: 'invocação', base: [650, 900, 750, 850, 850, 900, 850] },
  { nome: 'Engenheiro Arcano', grupo: 'invocação', base: [750, 900, 800, 850, 850, 850, 700] },
  { nome: 'Conjurador', grupo: 'invocação', base: [650, 950, 750, 900, 950, 950, 800] },

  { nome: 'Cavaleiro Arcano', grupo: 'híbrido', base: [900, 800, 850, 800, 850, 800, 750] },
  { nome: 'Ceifador', grupo: 'híbrido', base: [950, 750, 800, 850, 750, 800, 850] },
  { nome: 'Espadachim Mágico', grupo: 'híbrido', base: [950, 800, 800, 800, 800, 750, 850] },
  { nome: 'Caçador de Dragões', grupo: 'híbrido', base: [1000, 600, 850, 800, 600, 800, 750] },
  { nome: 'Vampiro', grupo: 'híbrido', base: [900, 800, 800, 850, 800, 850, 800] },
  { nome: 'Manipulador de Sombras', grupo: 'híbrido', base: [900, 800, 800, 800, 750, 800, 900] },
  { nome: 'Transcendente', grupo: 'híbrido', base: [850, 800, 850, 850, 800, 850, 800] },
  { nome: 'Soberano', grupo: 'híbrido', base: [850, 850, 800, 800, 800, 800, 750] },
];

// Gerador pseudoaleatório com semente (mulberry32), para repetir o resultado.
function criarRng(seed) {
  let a = seed >>> 0;
  return function () {
    a |= 0;
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
const rng = criarRng(SEED);

const fmt = (v, casas = 1) => v.toLocaleString('pt-BR', { minimumFractionDigits: casas, maximumFractionDigits: casas });
const fmtInt = (v) => Math.round(v).toLocaleString('pt-BR');
const pct = (v) => `${fmt(v * 100)}%`;

// Calcula HP, MP, atributos efetivos e chance de crítico a partir dos 7 valores sorteados.
function derivar(nft) {
  const { atk, def, sor } = nft;
  const inteligencia = nft.int;
  const mag = nft.mag;
  nft.hp = Math.round(
    HP_MIN + ((def.fisica + def.magica) / 2 - ATRIB_MIN) * ((HP_MAX - HP_MIN) / (ATRIB_MAX - ATRIB_MIN)),
  );
  nft.mp = MP_MIN + (mag - ATRIB_MIN) * ((MP_MAX - MP_MIN) / (ATRIB_MAX - ATRIB_MIN));
  nft.atkMagicoFinal = Math.round(atk.magico * (1 + inteligencia / 1000));
  nft.defMagicaFinal = Math.round(def.magica * (1 + mag / 1000));
  nft.crit = CRIT_MIN + (sor - ATRIB_MIN) * ((CRIT_MAX - CRIT_MIN) / (ATRIB_MAX - ATRIB_MIN));
  return nft;
}

// Carta com atributos já definidos (usada nos testes de mecânica).
function criarNft(id, atributos, meta = {}) {
  const a = atributos;
  return derivar({
    id,
    classe: meta.classe ?? 'Teste',
    grupo: meta.grupo ?? '—',
    raridade: meta.raridade ?? '—',
    especialidade: meta.especialidade ?? '—',
    fracao: meta.fracao ?? null,
    atk: { fisico: a.atkFisico, magico: a.atkMagico },
    def: { fisica: a.defFisica, magica: a.defMagica },
    int: a.int,
    mag: a.mag,
    sor: a.sor,
    vitorias: 0,
  });
}

function valoresDe(n) {
  return [n.atk.fisico, n.atk.magico, n.def.fisica, n.def.magica, n.int, n.mag, n.sor];
}

// Sorteia os 7 atributos de uma carta: base da classe × fração da raridade (teto),
// com cada atributo variando de 90% a 100% do teto.
function gerarAtributos(classe, raridade) {
  const a = {};
  ATRIBUTOS_NOMES.forEach((nome, i) => {
    const teto = classe.base[i] * raridade.fracao;
    const min = Math.max(ATRIB_MIN, Math.ceil(teto * VARIACAO_MIN));
    const max = Math.min(ATRIB_MAX, Math.floor(teto));
    a[nome] = min + Math.floor(rng() * (max - min + 1));
  });
  return a;
}

// Gera uma carta única. Se classe, raridade e atributos já existirem em `usados`, sorteia de novo.
function gerarCarta(id, classe, raridade, usados = null) {
  let a;
  for (;;) {
    a = gerarAtributos(classe, raridade);
    if (!usados) break;
    const chave = `${classe.nome}|${raridade.nome}|${ATRIBUTOS_NOMES.map((n) => a[n]).join(',')}`;
    if (!usados.has(chave)) {
      usados.add(chave);
      break;
    }
  }
  return criarNft(id, a, {
    classe: classe.nome,
    grupo: classe.grupo,
    raridade: raridade.nome,
    especialidade: raridade.especialidade,
    fracao: raridade.fracao,
  });
}

function sortearRaridade() {
  let r = rng() * 100;
  for (const rar of RARIDADES) {
    if (r < rar.chance) return rar;
    r -= rar.chance;
  }
  return RARIDADES[RARIDADES.length - 1];
}

function danoBase(ataque, defesa) {
  return Math.max(1, Math.round((ataque * 1000) / (1000 + defesa)));
}

const estatisticas = {
  batalhas: 0,
  turnos: 0,
  maxTurnos: 0,
  ataques: 0,
  magias: 0,
  crits: 0,
  critEsperado: 0,
  acimaDoLimite: 0,
};
function zerarEstatisticas() {
  for (const k of Object.keys(estatisticas)) estatisticas[k] = 0;
}

// Duelo 1 contra 1 por turnos. Retorna o vencedor.
function batalhar(a, b) {
  let hpA = a.hp;
  let hpB = b.hp;
  let mpA = a.mp;
  let mpB = b.mp;
  let turnos = 0;
  let vez = rng() < 0.5 ? 0 : 1;

  while (turnos < MAX_TURNOS) {
    if (hpA <= 0 || hpB <= 0) break;
    const atacante = vez === 0 ? a : b;
    const defensor = vez === 0 ? b : a;
    const mp = vez === 0 ? mpA : mpB;
    const danoFis = danoBase(atacante.atk.fisico, defensor.def.fisica);
    const danoMag = danoBase(atacante.atkMagicoFinal, defensor.defMagicaFinal);

    let dano;
    let usouMagia = false;
    if (mp >= CUSTO_MP_MAGIA && danoMag >= danoFis) {
      dano = danoMag;
      usouMagia = true;
      if (vez === 0) mpA -= CUSTO_MP_MAGIA;
      else mpB -= CUSTO_MP_MAGIA;
    } else {
      dano = danoFis;
    }

    const chanceCrit = atacante.crit / 100;
    const critou = rng() < chanceCrit;
    estatisticas.critEsperado += chanceCrit;
    if (critou) dano = Math.round(dano * CRIT_MULT);
    if (vez === 0) hpB -= dano;
    else hpA -= dano;

    estatisticas.ataques++;
    if (usouMagia) estatisticas.magias++;
    if (critou) estatisticas.crits++;
    turnos++;
    vez = 1 - vez;
  }

  if (turnos > estatisticas.maxTurnos) estatisticas.maxTurnos = turnos;
  estatisticas.turnos += turnos;

  if (hpA <= 0 && hpB <= 0) return rng() < 0.5 ? a : b;
  if (hpB <= 0) return a;
  if (hpA <= 0) return b;

  // Limite de turnos: vence quem tem a maior fração de HP restante.
  estatisticas.acimaDoLimite++;
  const fracA = hpA / a.hp;
  const fracB = hpB / b.hp;
  if (fracA === fracB) return rng() < 0.5 ? a : b;
  return fracA > fracB ? a : b;
}

const erros = [];
const inicio = performance.now();

// ---------------------------------------------------------------- mecânica
function testarMecanica() {
  console.log('Mecânica de batalha:');
  const fraco = criarNft(0, {
    atkFisico: 100,
    atkMagico: 100,
    defFisica: 100,
    defMagica: 100,
    int: 100,
    mag: 100,
    sor: 100,
  });
  const forte = criarNft(0, {
    atkFisico: 1000,
    atkMagico: 1000,
    defFisica: 1000,
    defMagica: 1000,
    int: 1000,
    mag: 1000,
    sor: 1000,
  });

  if (fraco.hp !== 1000 || forte.hp !== 100000) erros.push(`HP fora dos extremos (${fraco.hp}, ${forte.hp})`);
  if (fraco.mp !== 1000 || forte.mp !== 10000) erros.push(`MP fora dos extremos (${fraco.mp}, ${forte.mp})`);
  if (Math.abs(fraco.crit - 0.1) > 1e-9 || Math.abs(forte.crit - 100) > 1e-9) {
    erros.push(`crítico fora dos extremos (${fraco.crit}, ${forte.crit})`);
  }
  if (fraco.atkMagicoFinal !== 110 || forte.atkMagicoFinal !== 2000) {
    erros.push(`atk mágico efetivo errado (${fraco.atkMagicoFinal}, ${forte.atkMagicoFinal})`);
  }
  if (fraco.defMagicaFinal !== 110 || forte.defMagicaFinal !== 2000) {
    erros.push(`def mágica efetiva errada (${fraco.defMagicaFinal}, ${forte.defMagicaFinal})`);
  }
  if (danoBase(1000, 1000) !== 500 || danoBase(110, 2000) !== 37) {
    erros.push(`fórmula de dano errada (${danoBase(1000, 1000)}, ${danoBase(110, 2000)})`);
  }
  console.log('  extremos: fraco = 1000 HP / 1000 MP / 0,1% crítico / atk mágico 110 / def mágica 110');
  console.log('           forte = 100000 HP / 10000 MP / 100% crítico / atk mágico 2000 / def mágica 2000');

  let vitoriasForte = 0;
  for (let i = 0; i < 200; i++) if (batalhar(forte, fraco) === forte) vitoriasForte++;
  if (vitoriasForte !== 200) erros.push(`duelo forte x fraco: forte venceu ${vitoriasForte} de 200`);
  console.log(`  duelo forte x fraco: forte venceu ${vitoriasForte} de 200`);
  zerarEstatisticas();
}

testarMecanica();

// ---------------------------------------------------------------- definições
function testarDefinicoes() {
  if (CLASSES.length !== 50) erros.push(`classes: ${CLASSES.length} (esperado 50)`);
  if (new Set(CLASSES.map((c) => c.nome)).size !== CLASSES.length) erros.push('nome de classe repetido');
  for (const c of CLASSES) {
    if (c.base.length !== 7) erros.push(`${c.nome}: ${c.base.length} atributos base (esperado 7)`);
    for (const v of c.base) {
      if (!Number.isInteger(v) || v < 500 || v > ATRIB_MAX) erros.push(`${c.nome}: base ${v} fora de 500–${ATRIB_MAX}`);
    }
  }
  if (new Set(CLASSES.map((c) => c.base.join(','))).size !== CLASSES.length) erros.push('duas classes com o mesmo perfil base');
  if (RARIDADES.reduce((a, r) => a + r.chance, 0) !== 100) erros.push('chances de raridade não somam 100%');

  console.log('\nDefinições:');
  console.log(`  classes: ${CLASSES.length}, perfis base únicos: ${new Set(CLASSES.map((c) => c.base.join(','))).size}`);
  console.log('  raridades: ' + RARIDADES.map((r) => `${r.nome} (${r.especialidade}, ${r.fracao * 100}%, chance ${r.chance}%)`).join('; '));
}

testarDefinicoes();

function testarProbabilidadesRaridade() {
  console.log('\nProbabilidades de raridade no gacha:');
  const N = 200000;
  const contagem = new Map(RARIDADES.map((r) => [r.nome, 0]));
  for (let i = 0; i < N; i++) {
    const rar = sortearRaridade();
    contagem.set(rar.nome, contagem.get(rar.nome) + 1);
  }
  for (const rar of RARIDADES) {
    const p = rar.chance / 100;
    const obs = contagem.get(rar.nome) / N;
    const tol = 4.5 * Math.sqrt((p * (1 - p)) / N);
    console.log(`  ${rar.nome.padEnd(9)} ${pct(obs).padStart(6)} (esperado ${String(rar.chance).padStart(2)}%)`);
    if (Math.abs(obs - p) > tol) {
      erros.push(`raridade ${rar.nome}: saiu ${pct(obs)} (esperado ${rar.chance}%)`);
    }
  }
  if ([...contagem.values()].reduce((a, n) => a + n, 0) !== N) erros.push('sorteio de raridade perdeu cartas');
}

testarProbabilidadesRaridade();

// ---------------------------------------------------------------- NFTs
const usados = new Set();
const nfts = Array.from({ length: QTD }, (_, i) => {
  const classe = CLASSES[i % CLASSES.length];
  const raridade = RARIDADES[Math.floor(i / CLASSES.length) % RARIDADES.length];
  return gerarCarta(i + 1, classe, raridade, usados);
});

for (const n of nfts) {
  const classe = CLASSES.find((c) => c.nome === n.classe);
  const rar = RARIDADES.find((r) => r.nome === n.raridade);
  const valores = valoresDe(n);
  ATRIBUTOS_NOMES.forEach((nome, i) => {
    const v = valores[i];
    const teto = classe.base[i] * rar.fracao;
    const min = Math.max(ATRIB_MIN, Math.ceil(teto * VARIACAO_MIN));
    const max = Math.min(ATRIB_MAX, Math.floor(teto));
    if (!Number.isInteger(v) || v < min || v > max) {
      erros.push(`NFT #${n.id} (${n.classe}, ${n.raridade}): ${nome}=${v} fora de ${min}–${max}`);
    }
  });
  if (!Number.isInteger(n.hp) || n.hp < HP_MIN || n.hp > HP_MAX) erros.push(`NFT #${n.id}: HP=${n.hp} fora de ${HP_MIN}–${HP_MAX}`);
  if (!Number.isInteger(n.mp) || n.mp < MP_MIN || n.mp > MP_MAX) erros.push(`NFT #${n.id}: MP=${n.mp} fora de ${MP_MIN}–${MP_MAX}`);
  if (n.crit < CRIT_MIN || n.crit > CRIT_MAX) erros.push(`NFT #${n.id}: crítico=${n.crit} fora de ${CRIT_MIN}–${CRIT_MAX}`);
}

if (new Set(nfts.map((n) => `${n.classe}|${n.raridade}|${valoresDe(n).join(',')}`)).size !== nfts.length) {
  erros.push('há NFTs repetidos (mesma classe, raridade e atributos)');
}

const presentes = new Set(nfts.map((n) => n.classe));
const contagemRar = new Map(RARIDADES.map((r) => [r.nome, nfts.filter((n) => n.raridade === r.nome).length]));
if (QTD >= 200) {
  if (presentes.size !== CLASSES.length) erros.push(`classes presentes: ${presentes.size} (esperado ${CLASSES.length})`);
  for (const rar of RARIDADES) {
    if (contagemRar.get(rar.nome) === 0) erros.push(`nenhuma carta da raridade ${rar.nome}`);
  }
}

// Na mesma classe, todo atributo de uma raridade maior deve superar o da raridade anterior.
if (QTD >= 200) {
  for (const c of CLASSES) {
    const porRaridade = RARIDADES.map((r) => nfts.find((n) => n.classe === c.nome && n.raridade === r.nome));
    for (let k = 0; k < porRaridade.length - 1; k++) {
      const baixa = valoresDe(porRaridade[k]);
      const alta = valoresDe(porRaridade[k + 1]);
      if (alta.some((v, i) => v <= baixa[i])) {
        erros.push(`${c.nome}: ${RARIDADES[k + 1].nome} não superou ${RARIDADES[k].nome} em todos os atributos`);
        break;
      }
    }
  }
}

// Cartas diferentes com a mesma classe e a mesma raridade.
function testarCartasDiferentes() {
  console.log('\nExemplo de cartas da mesma classe e raridade (Guerreiro, raro):');
  console.log('  #     atkF atkM defF defM  INT  mag  sor');
  const vistos = new Set();
  const amostra = Array.from({ length: 5 }, (_, i) => gerarCarta(9001 + i, CLASSES[0], RARIDADES[0], vistos));
  for (const n of amostra) {
    console.log(
      `  ${String(n.id).padStart(4)} ${valoresDe(n).map((v) => String(v).padStart(4)).join(' ')}`,
    );
  }
  const assinaturas = new Set(amostra.map((n) => valoresDe(n).join(',')));
  if (assinaturas.size !== amostra.length) erros.push('cartas da mesma classe e raridade saíram iguais');
  console.log(`  cartas diferentes: ${assinaturas.size} de ${amostra.length}`);
}

testarCartasDiferentes();

// Todos contra todos, uma batalha por par.
const inicioBatalhas = performance.now();
for (let i = 0; i < QTD; i++) {
  for (let j = i + 1; j < QTD; j++) {
    const vencedor = batalhar(nfts[i], nfts[j]);
    vencedor.vitorias++;
    estatisticas.batalhas++;
  }
}
const msBatalhas = performance.now() - inicioBatalhas;

const esperadas = (QTD * (QTD - 1)) / 2;
const somaVitorias = nfts.reduce((a, n) => a + n.vitorias, 0);
if (estatisticas.batalhas !== esperadas) erros.push(`batalhas: ${estatisticas.batalhas} (esperado ${esperadas})`);
if (somaVitorias !== estatisticas.batalhas) erros.push(`vitórias somam ${somaVitorias} (esperado ${estatisticas.batalhas})`);
if (estatisticas.acimaDoLimite > 0) erros.push(`${estatisticas.acimaDoLimite} batalha(s) passaram de ${MAX_TURNOS} turnos`);

// ---------------------------------------------------------------- relatório
const mediaDe = (lista, fn) => lista.reduce((a, n) => a + fn(n), 0) / lista.length;
const minDe = (lista, fn) => Math.min(...lista.map(fn));
const maxDe = (lista, fn) => Math.max(...lista.map(fn));

console.log(`\nSimulação: ${QTD} NFTs, ${presentes.size} classes, ${RARIDADES.filter((r) => contagemRar.get(r.nome) > 0).length} raridades, todos contra todos = ${fmtInt(estatisticas.batalhas)} batalhas (semente ${SEED}).`);

console.log('\nRaridades (teto = base da classe × fração; cada atributo sorteia 90%–100% do teto):');
console.log('raridade   especialidade    fração  chance  cartas   atributo médio   faixa observada');
for (const rar of RARIDADES) {
  const grupo = nfts.filter((n) => n.raridade === rar.nome);
  if (grupo.length === 0) continue;
  const todos = grupo.flatMap(valoresDe);
  console.log(
    `${rar.nome.padEnd(9)} ${rar.especialidade.padEnd(15)} ${(rar.fracao * 100).toFixed(0).padStart(5)}% ${String(rar.chance).padStart(6)}% ` +
      `${String(grupo.length).padStart(7)} ${fmt(mediaDe(todos, (v) => v)).padStart(13)} ${String(minDe(todos, (v) => v)).padStart(6)}–${maxDe(todos, (v) => v)}`,
  );
}

const aproveitamento = (n) => (QTD > 1 ? n.vitorias / (QTD - 1) : 0);

console.log('\nAproveitamento por raridade:');
console.log('raridade   cartas   vitórias médias   aproveitamento médio   mín–máx de vitórias');
for (const rar of RARIDADES) {
  const grupo = nfts.filter((n) => n.raridade === rar.nome);
  if (grupo.length === 0) continue;
  console.log(
    `${rar.nome.padEnd(9)} ${String(grupo.length).padStart(7)} ${fmt(mediaDe(grupo, (n) => n.vitorias)).padStart(16)} ` +
      `${pct(mediaDe(grupo, aproveitamento)).padStart(21)} ${String(minDe(grupo, (n) => n.vitorias)).padStart(8)}–${maxDe(grupo, (n) => n.vitorias)}`,
  );
}

const ordenados = [...nfts].sort((a, b) => b.vitorias - a.vitorias);

function linhaCarta(n) {
  return (
    `  ${String(n.id).padStart(3)} ${n.raridade.padEnd(9)} ${n.classe.padEnd(21)} ${String(n.vitorias).padStart(4)} ${pct(aproveitamento(n)).padStart(6)} ` +
    `${String(n.atk.fisico).padStart(5)} ${String(n.atk.magico).padStart(4)} ${String(n.def.fisica).padStart(4)} ${String(n.def.magica).padStart(4)} ` +
    `${String(n.int).padStart(4)} ${String(n.mag).padStart(4)} ${String(n.sor).padStart(4)} ${fmt(n.crit).padStart(7)} ` +
    `${String(n.hp).padStart(6)} ${String(n.mp).padStart(6)}`
  );
}

console.log(`\nAproveitamento individual (vitórias ÷ ${QTD - 1} batalhas):`);
console.log('  top 10:');
console.log('  #   raridade  classe                 vit     %   atkF atkM defF defM  INT  mag  sor   crit%     HP     MP');
for (const n of ordenados.slice(0, 10)) console.log(linhaCarta(n));
console.log('  últimos 5:');
for (const n of ordenados.slice(-5)) console.log(linhaCarta(n));

// Aproveitamento por classe (soma de todas as raridades).
const porClasse = CLASSES.map((c) => {
  const cartas = nfts.filter((n) => n.classe === c.nome);
  const jogos = cartas.length * (QTD - 1);
  const vitorias = cartas.reduce((a, n) => a + n.vitorias, 0);
  return { nome: c.nome, grupo: c.grupo, cartas: cartas.length, vitorias, taxa: jogos > 0 ? vitorias / jogos : 0 };
})
  .filter((c) => c.cartas > 0)
  .sort((a, b) => b.taxa - a.taxa);

if (porClasse.length >= 10) {
  console.log('\nAproveitamento por classe (todas as raridades somadas):');
  console.log('  top 5:');
  console.log('  posição  classe                 vitórias   aproveitamento');
  porClasse.slice(0, 5).forEach((c, i) => {
    console.log(`  ${String(i + 1).padStart(7)}  ${c.nome.padEnd(21)} ${String(c.vitorias).padStart(9)} ${pct(c.taxa).padStart(16)}`);
  });
  console.log('  5 piores (pior primeiro):');
  [...porClasse].slice(-5).reverse().forEach((c) => {
    const pos = porClasse.findIndex((x) => x.nome === c.nome) + 1;
    console.log(`  ${String(pos).padStart(7)}  ${c.nome.padEnd(21)} ${String(c.vitorias).padStart(9)} ${pct(c.taxa).padStart(16)}`);
  });
}

// Aproveitamento por grupo (média das classes do grupo).
if (porClasse.length >= 10) {
  const grupos = [...new Set(CLASSES.map((c) => c.grupo))];
  console.log('\nAproveitamento por grupo:');
  console.log('  grupo        classes   média    melhor classe            pior classe');
  for (const g of grupos) {
    const lista = porClasse.filter((c) => c.grupo === g);
    if (lista.length === 0) continue;
    const media = lista.reduce((a, c) => a + c.taxa, 0) / lista.length;
    console.log(
      `  ${g.padEnd(12)} ${String(lista.length).padStart(7)} ${pct(media).padStart(8)}   ` +
        `${(lista[0].nome + ' ' + pct(lista[0].taxa)).padEnd(24)} ${lista[lista.length - 1].nome} ${pct(lista[lista.length - 1].taxa)}`,
    );
  }
  console.log('  todas as 50 classes (posição, classe, aproveitamento):');
  const colunas = 2;
  const linhas = Math.ceil(porClasse.length / colunas);
  for (let i = 0; i < linhas; i++) {
    const partes = [];
    for (let c = 0; c < colunas; c++) {
      const item = porClasse[i + c * linhas];
      if (item) {
        const pos = porClasse.findIndex((x) => x.nome === item.nome) + 1;
        partes.push(`${String(pos).padStart(2)} ${item.nome.padEnd(21)} ${pct(item.taxa).padStart(6)}`);
      }
    }
    console.log('  ' + partes.join('   '));
  }
}

function correlacao(xs, ys) {
  const n = xs.length;
  const mx = xs.reduce((a, v) => a + v, 0) / n;
  const my = ys.reduce((a, v) => a + v, 0) / n;
  let num = 0;
  let dx = 0;
  let dy = 0;
  for (let i = 0; i < n; i++) {
    const a = xs[i] - mx;
    const b = ys[i] - my;
    num += a * b;
    dx += a * a;
    dy += b * b;
  }
  if (dx === 0 || dy === 0) return 0;
  return num / Math.sqrt(dx * dy);
}

const taxas = nfts.map(aproveitamento);

// Correlação dentro da raridade: remove o efeito da raridade e mostra o peso dos atributos.
function correlacaoDentroRaridade(fn) {
  const xs = [];
  const ys = [];
  for (const rar of RARIDADES) {
    const indices = nfts.map((_, i) => i).filter((i) => nfts[i].raridade === rar.nome);
    if (indices.length < 2) continue;
    const mx = indices.reduce((a, i) => a + fn(nfts[i]), 0) / indices.length;
    const my = indices.reduce((a, i) => a + taxas[i], 0) / indices.length;
    for (const i of indices) {
      xs.push(fn(nfts[i]) - mx);
      ys.push(taxas[i] - my);
    }
  }
  return correlacao(xs, ys);
}

const ATRIBUTOS = [
  ['atk físico', (n) => n.atk.fisico],
  ['atk mágico', (n) => n.atk.magico],
  ['def física', (n) => n.def.fisica],
  ['def mágica', (n) => n.def.magica],
  ['INT', (n) => n.int],
  ['mag', (n) => n.mag],
  ['sor', (n) => n.sor],
];

console.log('\nEfeito de cada atributo no aproveitamento:');
console.log('atributo      correlação geral   dentro da raridade');
for (const [nome, fn] of ATRIBUTOS) {
  const geral = correlacao(nfts.map(fn), taxas);
  const dentro = correlacaoDentroRaridade(fn);
  console.log(`${nome.padEnd(12)} ${fmt(geral, 2).padStart(15)} ${fmt(dentro, 2).padStart(21)}`);
}

const turnosMedios = estatisticas.turnos / estatisticas.batalhas;
const pctMagia = estatisticas.magias / estatisticas.ataques;
const pctCrit = estatisticas.crits / estatisticas.ataques;
const critEsperado = estatisticas.critEsperado / estatisticas.ataques;
console.log('\nComportamento em batalha:');
console.log(`  turnos por batalha: média ${fmt(turnosMedios)}, máximo ${estatisticas.maxTurnos}`);
console.log(`  ataques: ${fmtInt(estatisticas.ataques)} no total; ${pct(pctMagia)} foram mágicos e ${pct(1 - pctMagia)} físicos`);
console.log(`  críticos: ${pct(pctCrit)} dos ataques (esperado ${pct(critEsperado)} pela chance de cada atacante)`);
console.log(`  batalhas acima de ${MAX_TURNOS} turnos: ${estatisticas.acimaDoLimite}`);
console.log(`  tempo das batalhas: ${Math.round(msBatalhas)} ms`);

const ms = Math.round(performance.now() - inicio);
if (ms > LIMITE_MS) erros.push(`teste demorou ${ms} ms (limite ${LIMITE_MS} ms)`);
console.log(`\nTempo: ${ms} ms.`);
console.log(`Erros: ${erros.length === 0 ? 'nenhum' : erros.join('; ')}`);
process.exit(erros.length === 0 ? 0 : 1);
