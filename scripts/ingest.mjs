// NOESIS ingestion: reads the two source CSVs and bakes static JSON for the app.
// Re-runnable:  npm run ingest
// Source paths can be overridden:
//   NOESIS_PHILOSOPHERS_CSV=/path/merged-philosophers.csv \
//   NOESIS_CORPUS_CSV=/path/corpus-index.csv npm run ingest
// Defaults assume this repo sits beside philosophers-500/ and philosophers-corpus/.
// Only metadata, argument labels, statuses and lawful source links are baked.
// No corpus text is read or copied; local_path/sha256/size are deliberately dropped.
import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const PHIL_CSV = process.env.NOESIS_PHILOSOPHERS_CSV || join(root, '..', 'philosophers-500', 'merged-philosophers.csv');
const CORPUS_CSV = process.env.NOESIS_CORPUS_CSV || join(root, '..', 'philosophers-corpus', 'corpus-index.csv');

// Minimal semicolon-CSV parser (handles quoted fields and "" escapes).
function parseCsv(text) {
  const rows = [];
  let row = [], field = '', quoted = false;
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (quoted) {
      if (c === '"') { if (text[i + 1] === '"') { field += '"'; i++; } else quoted = false; }
      else field += c;
    } else if (c === '"') quoted = true;
    else if (c === ';') { row.push(field); field = ''; }
    else if (c === '\n' || c === '\r') {
      if (c === '\r' && text[i + 1] === '\n') i++;
      row.push(field); field = '';
      if (row.some((f) => f.trim() !== '')) rows.push(row);
      row = [];
    } else field += c;
  }
  if (field !== '' || row.length) { row.push(field); if (row.some((f) => f.trim() !== '')) rows.push(row); }
  const [head, ...body] = rows;
  return body.map((r) => Object.fromEntries(head.map((h, i) => [h.trim(), (r[i] ?? '').trim()])));
}

// --- Era derivation -------------------------------------------------------
// Heuristic, documented as such on the site: take the first explicit year in
// the dates string (birth/floruit as recorded), honouring BCE; fall back to a
// named century. Unparseable dates stay "Unknown" rather than being guessed.
export function startYear(dates) {
  const d = (dates || '').toLowerCase();
  const m = d.match(/(\d{1,4})\s*(bce|bc|ce)?\b/);
  if (m && (m[1].length >= 3 || m[2] || /^\s*(c\.|fl\.|circa)/.test(d) || /\d\s*[-–]/.test(d))) {
    const y = parseInt(m[1], 10);
    const after = d.slice(m.index + m[0].length, m.index + m[0].length + 14);
    if (m[2] === 'bce' || m[2] === 'bc' || /\b(bce|bc)\b/.test(after)) return -y;
    return y;
  }
  const c = d.match(/(\d{1,2})(?:st|nd|rd|th)\s+century\s*(bce|bc)?/);
  if (c) { const y = (parseInt(c[1], 10) - 1) * 100 + 50; return c[2] ? -y : y; }
  return null;
}
const ERAS = [
  [-500, 'Before 500 BCE'], [0, '500–1 BCE'], [1000, '1–1000'], [1500, '1001–1500'],
  [1800, '1501–1800'], [1900, '1801–1900'], [Infinity, '1901–present'],
];
export function eraOf(year) {
  if (year === null) return 'Unknown';
  return ERAS.find(([lim]) => year <= lim)[1];
}

// --- Bloc derivation ------------------------------------------------------
// A civilisational-geographic bloc, derived from the region field first
// (first-named region wins for multi-region lives), then tradition/language
// as fallback. Ancient Greek/Roman/Byzantine worlds form their own bloc
// because grouping Aristotle with modern Europe, or Alexandria with modern
// Egypt, would mislead. al-Andalus sits with the Islamic & West Asian world
// by tradition, not with geographic Iberia. Modern Australia / Aotearoa sit
// in Southeast Asia & Pacific by geography. Anything unmatched is honestly
// labelled "Other / unplaced" instead of forced.
const BLOCS = [
  ['Ancient Mediterranean', '#b58900'],
  ['South Asia', '#d95d26'],
  ['East Asia', '#b23a48'],
  ['Southeast Asia & Pacific', '#17877b'],
  ['Islamic & West Asian world', '#2563a8'],
  ['Africa', '#6c4ab0'],
  ['Europe', '#3f4a6b'],
  ['North America', '#4c956c'],
  ['Latin America & Caribbean', '#c94f7c'],
  ['Other / unplaced', '#8a8578'],
];
const has = (s, words) => words.some((w) => s.includes(w));
function blocOf(r, year) {
  const region = r.region.toLowerCase();
  const first = region.split(/\s+and\s+|,/)[0];
  const trad = r.tradition_or_school.toLowerCase();
  const lang = r.source_language.toLowerCase();
  const ancientPlaces = ['athens', 'greece', 'greek', 'rome', 'roman', 'ionia', 'sicily', 'alexandria',
    'hellenistic', 'byzantine', 'constantinople', 'thrace', 'cyprus', 'pergamon', 'rhodes', 'sinope',
    'elea', 'croton', 'abdera', 'miletus', 'ephesus', 'assos', 'apamea', 'tyre', 'cyrene', 'leontini',
    'colophon', 'chaeronea', 'clazomenae', 'akragas', 'elis', 'phrygia', 'samos', 'cnossus', 'ceos',
    'iasus', 'damascus byzantine', 'mistra', 'thessalonica'];
  if (has(region, ['byzantine', 'constantinople', 'mistra', 'thessalonica']) ||
      ((year === null || year <= 600) && has(first, ancientPlaces))) return 'Ancient Mediterranean';
  const rules = [
    ['East Asia', ['china', 'japan', 'korea', 'vietnam', 'taiwan']],
    ['Southeast Asia & Pacific', ['indonesia', 'malaysia', 'thailand', 'philippines', 'myanmar', 'burma',
      'pacific', 'tonga', 'fiji', 'samoa', 'kiribati', 'aotearoa', 'new zealand', 'australia', 'māori', 'goenpul']],
    ['South Asia', ['india', 'kashmir', 'mithila', 'bengal', 'gandhara', 'sri lanka', 'nepal', 'tibet',
      'punjab', 'lahore', 'gujarat', 'delhi', 'pakistan', 'karnataka', 'himalaya']],
    ['Islamic & West Asian world', ['persia', 'iran', 'baghdad', 'basra', 'arabia', 'iraq', 'syria',
      'palestine', 'israel', 'ottoman', 'turkey', 'anatolia', 'khwarazm', 'ghazna', 'samarkand',
      'central asia', 'kazakhstan', 'aleppo', 'medina', 'andalusia', 'al-andalus', 'granada', 'cairo']],
    ['Latin America & Caribbean', ['latin america', 'mexico', 'peru', 'argentina', 'brazil', 'caribbean',
      'cuba', 'jamaica', 'martinique', 'hispaniola', 'andes', 'mesoamerica', 'texcoco', 'uruguay', 'bolivia']],
    ['North America', ['united states', 'canada', 'indigenous north america', 'standing rock',
      'haudenosaunee', 'nishnaabeg']],
    ['Africa', ['africa', 'ghana', 'senegal', 'kenya', 'nigeria', 'ethiopia', 'benin', 'guinea',
      'cameroon', 'congo', 'tanzania', 'sokoto', 'yoruba', 'igbo', 'egypt', 'morocco', 'algeria', 'libya']],
    ['Europe', ['europe', 'germany', 'german', 'france', 'britain', 'england', 'scotland', 'ireland',
      'italy', 'spain', 'portugal', 'poland', 'russia', 'austria', 'netherlands', 'denmark', 'hungary',
      'czechoslovakia', 'slovenia', 'croatia', 'yugoslavia', 'ukraine', 'estonia', 'bulgaria', 'belgium',
      'finland', 'romania', 'latvia', 'lithuania', 'sweden', 'norway', 'paris', 'geneva', 'chartres',
      'brabant', 'ghent', 'padua', 'provence', 'iberia', 'prussia', 'medieval latin', 'late antiquity', 'sápmi']],
  ];
  for (const [bloc, words] of rules) if (has(first, words)) {
    // Post-600 Egypt/Morocco/Algeria belong with the Islamic world by tradition.
    if (bloc === 'Africa' && year !== null && year > 600 && has(first, ['egypt', 'morocco', 'algeria', 'maghreb']))
      return 'Islamic & West Asian world';
    return bloc;
  }
  for (const [bloc, words] of rules) if (has(region, words)) return bloc;
  if (has(trad, ['vedanta', 'nyaya', 'jain', 'upanishad', 'mimamsa', 'samkhya', 'yoga', 'carvaka', 'shaiva', 'vaishnava']) || has(lang, ['sanskrit', 'pali'])) return 'South Asia';
  if (has(trad, ['confucian', 'daoist', 'taoist', 'mohist', 'legalist']) || has(lang, ['classical chinese', 'japanese', 'korean'])) return 'East Asia';
  if (has(trad, ['islamic', 'sufi', 'kalam', 'falsafa']) || has(lang, ['arabic', 'persian'])) return 'Islamic & West Asian world';
  if (has(lang, ['ancient greek']) && (year === null || year <= 600)) return 'Ancient Mediterranean';
  if (has(lang, ['latin', 'french', 'german', 'english', 'italian', 'spanish', 'russian', 'dutch', 'polish'])) return 'Europe';
  return 'Other / unplaced';
}

// --- Load -----------------------------------------------------------------
const philRows = parseCsv(readFileSync(PHIL_CSV, 'utf8'));
const corpusRows = parseCsv(readFileSync(CORPUS_CSV, 'utf8'));
if (philRows.length !== 634) console.warn(`WARNING: expected 634 philosophers, read ${philRows.length}`);

const textsById = new Map();
for (const t of corpusRows) {
  const id = Number(t.merged_number);
  if (!textsById.has(id)) textsById.set(id, []);
  textsById.get(id).push({
    title: t.text_title, edition: t.edition, translator: t.translator, language: t.language,
    licence: t.licence_basis, status: t.status, sourceUrl: t.source_url,
    translationStatus: t.translation_status,
  });
}

const splitList = (s) => (s || '').split('|').map((x) => x.trim()).filter(Boolean);
const philosophers = philRows.map((r) => {
  const id = Number(r.merged_number);
  const year = startYear(r.dates);
  const texts = textsById.get(id) || [];
  return {
    id, name: r.name, dates: r.dates, year, era: eraOf(year), region: r.region,
    tradition: r.tradition_or_school, bloc: blocOf(r, year),
    keyTexts: splitList(r.key_texts), arguments: splitList(r.formalisable_arguments),
    type: r.formalisation_type, load: r.interpretation_load, language: r.source_language,
    publicDomainTranslation: r.public_domain_translation,
    inFormalisationMap: r.in_formalisation_map === 'yes',
    inGreatest500: r.in_greatest_500 === 'yes',
    rank: r.greatest_rank ? Number(r.greatest_rank) : null,
    corpusStatuses: [...new Set(texts.map((t) => t.status))],
    texts,
  };
});

// --- Formalisation status -------------------------------------------------
// The formalisation leg (all 634, depth tiers) publishes
// formalisation/status.json. Expected schema (tolerant normaliser below):
//   { snapshotDate, toolchain,
//     counts: { proved, statement, pending },          // argument counts
//     perPhilosopher: { "<merged_number>": { status, proved, statement, pending } },
//     provedCores: [ { philosopher, argument, theorem, code, reading, note } ] }
// Depth tiers: proved = kernel-checked derivation; statement = formal
// statement written, proof pending; pending = mapped only.
// If status.json is absent, fall back to data/formalisation-status.json
// (coordinator-edited), and if that has no entries either, everything is
// honestly pending. This script never invents a checked proof.
function loadFormalisation(totalArguments) {
  const statusPath = join(root, 'formalisation', 'status.json');
  const fallbackPath = join(root, 'data', 'formalisation-status.json');
  let raw = null, source = 'none';
  if (existsSync(statusPath)) { raw = JSON.parse(readFileSync(statusPath, 'utf8')); source = 'formalisation/status.json'; }
  else if (existsSync(fallbackPath)) { raw = JSON.parse(readFileSync(fallbackPath, 'utf8')); source = 'data/formalisation-status.json'; }

  // Proved cores + statement records (real schema: slug, name, argument,
  // source_text, premises, conclusion, notes, theorems[]).
  const normCore = (e, tier) => ({
    philosopher: e.name || e.philosopher || '', slug: e.philosopher || '',
    argument: e.argument || e.title || '', sourceText: e.source_text || '',
    premises: e.premises || [], conclusion: e.conclusion || '',
    theorem: e.theorem || e.statement || '', theorems: e.theorems || [],
    code: e.code || '', reading: e.reading || '', note: e.notes || e.note || '',
    status: e.status || tier,
  });
  const cores = (raw?.proved_cores || raw?.provedCores || raw?.cores || raw?.entries || [])
    .map((e) => normCore(e, 'proved'));
  const statementRecords = (raw?.statement_records || []).map((e) => normCore(e, 'statement'));

  // Per-philosopher: keyed by slug with merged_number + best_status +
  // arguments{proved,statement,pending} (also tolerates id-keyed maps).
  const per = {}, slugToId = {};
  const rawPer = raw?.per_philosopher || raw?.perPhilosopher || raw?.philosophers || {};
  for (const [key, v] of Object.entries(rawPer)) {
    const e = typeof v === 'string' ? { status: v } : v;
    const id = e.merged_number ?? e.mergedNumber ?? (/^\d+$/.test(key) ? Number(key) : null);
    if (id === null) continue;
    slugToId[key] = id;
    const a = e.arguments && !Array.isArray(e.arguments) ? e.arguments : {};
    const proved = e.proved ?? a.proved ?? 0;
    const statement = e.statement ?? a.statement ?? 0;
    const pending = e.pending ?? a.pending ?? null;
    const argRecs = Array.isArray(e.arguments)
      ? e.arguments.map((r) => typeof r === 'string'
          ? { argument: r, status: 'pending' }
          : { argument: r.argument || r.title || '', status: r.status || 'pending' })
      : [];
    per[id] = {
      status: e.best_status || e.status || (proved > 0 ? 'proved' : statement > 0 ? 'statement' : 'pending'),
      proved, statement, pending, arguments: argRecs, texts: [],
      module: e.module || null,
    };
  }
  // Per-argument status from cores/statement records where names match.
  for (const rec of [...cores, ...statementRecords]) {
    const id = slugToId[rec.slug];
    if (id && per[id] && !per[id].arguments.some((r) => r.argument === rec.argument))
      per[id].arguments.push({ argument: rec.argument, status: rec.status });
  }
  // Per-text formalisation record status (inventory_status), by title.
  for (const v of Object.values(raw?.per_text || {})) {
    const id = slugToId[v.philosopher];
    if (id && per[id]) per[id].texts.push({
      argument: v.title, status: v.inventory_status || 'pending',
      argumentsIdentified: v.arguments_identified || [],
    });
  }

  const c = raw?.counts || {};
  const ca = c.arguments && typeof c.arguments === 'object' ? c.arguments : c;
  const counts = {
    proved: ca.proved ?? cores.length,
    statement: ca.statement ?? statementRecords.length,
    pending: ca.pending ?? null,
  };
  const argumentsIdentified = c.arguments_identified ?? ca.total ?? totalArguments;
  if (counts.pending === null)
    counts.pending = Math.max(0, argumentsIdentified - counts.proved - counts.statement);
  return {
    present: source === 'formalisation/status.json',
    source,
    snapshotDate: raw?.snapshot_date || raw?.snapshotDate || raw?.updated || null,
    // checked=false means the kernel build has not yet been run/passed:
    // proved-tier cores exist as code, but nothing may be claimed checked.
    checked: raw?.checked === true,
    lastCheckedDate: raw?.last_checked_date || null,
    toolchain: raw?.toolchain_detail || raw?.toolchain || null,
    note: raw?.note || '',
    interpretationChoices: raw?.interpretation_choices || [],
    argumentsIdentified,
    datasetArguments: c.dataset_arguments ?? totalArguments,
    extraArguments: c.extra_hand_deepened_arguments ?? 0,
    textRowsWithRecord: c.text_rows_with_record ?? null,
    counts, perPhilosopher: per, provedCores: cores, statementRecords,
  };
}
const totalArguments = philosophers.reduce((n, p) => n + p.arguments.length, 0);
const formalisation = loadFormalisation(totalArguments);
for (const p of philosophers) {
  p.formalisation = formalisation.perPhilosopher[p.id] ||
    { status: 'pending', proved: 0, statement: 0, pending: p.arguments.length, arguments: [], texts: [] };
}
formalisation.philosophersByStatus = philosophers.reduce((m, p) => {
  m[p.formalisation.status] = (m[p.formalisation.status] || 0) + 1; return m;
}, {});

// --- Circular layout ------------------------------------------------------
// One dot per philosopher. Each bloc owns an angular sector proportional to
// its count (small gaps between sectors); inside a sector dots fill concentric
// rows from the centre outward in era order, so earlier lives sit nearer the
// middle of their bloc. Positions are baked here so the rendered node count
// and geometry are verifiable from the data alone.
const CX = 500, CY = 500, R_IN = 185, R_OUT = 472, GAP_DEG = 1.6;
const byBloc = new Map(BLOCS.map(([b]) => [b, []]));
for (const p of philosophers) byBloc.get(p.bloc).push(p);
const present = BLOCS.filter(([b]) => byBloc.get(b).length > 0);
const totalGap = GAP_DEG * present.length;
let angle = -90; // start at top
const sectors = [];
for (const [bloc, color] of present) {
  const members = byBloc.get(bloc).sort((a, b) =>
    (a.year ?? 9999) - (b.year ?? 9999) || (a.rank ?? 9999) - (b.rank ?? 9999) || a.name.localeCompare(b.name));
  const sweep = ((360 - totalGap) * members.length) / philosophers.length;
  const a0 = angle + GAP_DEG / 2, a1 = angle + GAP_DEG / 2 + sweep;
  sectors.push({ bloc, color, count: members.length, a0, a1 });
  // Fill concentric rows: capacity of a row grows with its radius. Spacing is
  // solved from the sector area so every bloc fills the same annulus at the
  // same density (sector sweep is proportional to count, so spacing comes
  // out near-identical across blocs): n ≈ sweep·(R_OUT²−R_IN²)/(2·s²).
  const sweepRad = ((a1 - a0) * Math.PI) / 180;
  const spacing = 0.96 * Math.sqrt((sweepRad * (R_OUT ** 2 - R_IN ** 2)) / (2 * members.length));
  let placed = 0, radius = R_IN + spacing / 2;
  while (placed < members.length) {
    const arc = sweepRad * radius;
    const capacity = Math.max(1, Math.floor(arc / spacing));
    const take = Math.min(capacity, members.length - placed);
    for (let i = 0; i < take; i++) {
      // Dots sit at cell centres, inset from sector edges; a partial last
      // row is centred within the sector.
      const t = 0.5 + ((i + 0.5) / take - 0.5) * (take / capacity);
      const th = ((a0 + t * (a1 - a0)) * Math.PI) / 180;
      const p = members[placed++];
      p.x = Math.round((CX + radius * Math.cos(th)) * 10) / 10;
      p.y = Math.round((CY + radius * Math.sin(th)) * 10) / 10;
    }
    radius += spacing * 0.94;
    if (radius > R_OUT + spacing && placed < members.length)
      throw new Error(`Layout overflow in bloc ${bloc}: ${members.length - placed} unplaced`);
  }
  angle += sweep + GAP_DEG;
}
const placedCount = philosophers.filter((p) => p.x !== undefined).length;
if (placedCount !== philosophers.length) throw new Error(`Placed ${placedCount}/${philosophers.length}`);

// --- Tallies --------------------------------------------------------------
const tally = (rows, key) => Object.fromEntries(
  [...rows.reduce((m, r) => m.set(r[key], (m.get(r[key]) || 0) + 1), new Map())]
    .sort((a, b) => b[1] - a[1]));
const snapshotDate = new Date().toISOString().slice(0, 10);
const summary = {
  snapshotDate,
  philosophers: philosophers.length,
  corpusRows: corpusRows.length,
  corpusStatuses: tally(corpusRows, 'status'),
  archived: corpusRows.filter((r) => r.status.startsWith('ARCHIVED')).length,
  translationStatuses: tally(corpusRows, 'translation_status'),
  types: tally(philRows, 'formalisation_type'),
  loads: tally(philRows, 'interpretation_load'),
  eras: tally(philosophers, 'era'),
  blocs: sectors.map(({ bloc, color, count }) => ({ bloc, color, count })),
  inGreatest500: philosophers.filter((p) => p.inGreatest500).length,
  inFormalisationMap: philosophers.filter((p) => p.inFormalisationMap).length,
  argumentCount: totalArguments,
  keyTextCount: philosophers.reduce((n, p) => n + p.keyTexts.length, 0),
  formalisation: {
    present: formalisation.present, source: formalisation.source,
    snapshotDate: formalisation.snapshotDate, toolchain: formalisation.toolchain,
    counts: formalisation.counts,
    philosophersByStatus: formalisation.philosophersByStatus,
    provedCoreCount: formalisation.provedCores.length,
    checked: formalisation.checked,
    argumentsIdentified: formalisation.argumentsIdentified,
    datasetArguments: formalisation.datasetArguments,
    extraArguments: formalisation.extraArguments,
  },
};

// Slim nodes for the library (bundled); full details fetched on demand.
const library = {
  summary, sectors,
  nodes: philosophers.map((p) => ({
    id: p.id, name: p.name, dates: p.dates, era: p.era, region: p.region,
    tradition: p.tradition, bloc: p.bloc, type: p.type, load: p.load, rank: p.rank,
    corpusStatuses: p.corpusStatuses, fstatus: p.formalisation.status, x: p.x, y: p.y,
  })),
};
const details = Object.fromEntries(philosophers.map((p) => [p.id, p]));

mkdirSync(join(root, 'data'), { recursive: true });
mkdirSync(join(root, 'public', 'data'), { recursive: true });
writeFileSync(join(root, 'data', 'library.json'), JSON.stringify(library));
writeFileSync(join(root, 'data', 'details.json'), JSON.stringify(details));
writeFileSync(join(root, 'public', 'data', 'details.json'), JSON.stringify(details));
writeFileSync(join(root, 'data', 'summary.json'), JSON.stringify(summary, null, 2));
writeFileSync(join(root, 'data', 'formalisation.json'), JSON.stringify(formalisation, null, 2));
console.log(`Formalisation: source=${formalisation.source} counts=${JSON.stringify(formalisation.counts)} philosophers=${JSON.stringify(formalisation.philosophersByStatus)}`);
console.log(`Ingested ${philosophers.length} philosophers, ${corpusRows.length} corpus rows (snapshot ${snapshotDate})`);
console.log('Blocs:', summary.blocs.map((b) => `${b.bloc}=${b.count}`).join(', '));
console.log('Corpus statuses:', JSON.stringify(summary.corpusStatuses));
console.log(`Placed ${placedCount} nodes in the circle.`);
