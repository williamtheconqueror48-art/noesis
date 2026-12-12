'use client';
// The circular library. SVG, not canvas: 634 nodes is trivial for the DOM,
// and SVG gives each philosopher a real focusable, tappable element with a
// name — canvas would need a parallel hit-testing and accessibility layer
// re-implementing what the browser already does here.
// Geometry (baked by scripts/ingest.mjs): each bloc owns an angular sector
// proportional to its count; inside a sector, dots fill concentric rows from
// the centre outward in era order, so earlier lives sit nearer the middle.
import { useMemo, useRef, useState } from 'react';

const RANK_BANDS = [
  ['all', 'Any rank'],
  ['1-50', 'Greatest rank 1–50'],
  ['51-200', 'Greatest rank 51–200'],
  ['201-500', 'Greatest rank 201–500'],
  ['unranked', 'Outside the greatest 500'],
];
const STATUS_LABELS = {
  ARCHIVED_TEXT: 'Archived text',
  ARCHIVED_PDF: 'Archived PDF',
  ARCHIVED_HTML: 'Archived HTML',
  METADATA_ONLY_COPYRIGHT: 'Metadata only (copyright)',
  NO_LAWFUL_EDITION_FOUND: 'No lawful edition found',
  LOST_OR_FRAGMENTARY: 'Lost or fragmentary',
  WALL: 'Behind a wall',
};

const FSTATUS = {
  proved: ['Proved', '#276749'],
  statement: ['Statement', '#b58900'],
  pending: ['Pending', '#b3aa97'],
};

export default function Library({ nodes, sectors }) {
  const [colourMode, setColourMode] = useState('bloc');
  const [hover, setHover] = useState(null);
  const [selected, setSelected] = useState(null);
  const [detail, setDetail] = useState(null);
  const detailsCache = useRef(null);
  const [f, setF] = useState({
    q: '', bloc: 'all', era: 'all', type: 'all', load: 'all',
    rank: 'all', status: 'all', tradition: '', fstatus: 'all',
  });
  const set = (k) => (e) => setF((s) => ({ ...s, [k]: e.target.value }));

  const eras = useMemo(() => [...new Set(nodes.map((n) => n.era))], [nodes]);
  const traditions = useMemo(
    () => [...new Set(nodes.map((n) => n.tradition))].sort(), [nodes]);
  const colorOf = useMemo(
    () => Object.fromEntries(sectors.map((s) => [s.bloc, s.color])), [sectors]);

  const matches = (n) => {
    if (f.q && !n.name.toLowerCase().includes(f.q.toLowerCase())) return false;
    if (f.bloc !== 'all' && n.bloc !== f.bloc) return false;
    if (f.era !== 'all' && n.era !== f.era) return false;
    if (f.type !== 'all' && n.type !== f.type) return false;
    if (f.load !== 'all' && n.load !== f.load) return false;
    if (f.status !== 'all' && !n.corpusStatuses.includes(f.status)) return false;
    if (f.fstatus !== 'all' && n.fstatus !== f.fstatus) return false;
    if (f.tradition && !n.tradition.toLowerCase().includes(f.tradition.toLowerCase())) return false;
    if (f.rank === 'unranked' && n.rank !== null) return false;
    if (f.rank.includes('-')) {
      const [lo, hi] = f.rank.split('-').map(Number);
      if (n.rank === null || n.rank < lo || n.rank > hi) return false;
    }
    return true;
  };
  const matchCount = nodes.filter(matches).length;
  const filtering = JSON.stringify(f) !== JSON.stringify({
    q: '', bloc: 'all', era: 'all', type: 'all', load: 'all',
    rank: 'all', status: 'all', tradition: '', fstatus: 'all',
  });

  async function open(node) {
    setSelected(node);
    setDetail(null);
    if (!detailsCache.current) {
      const res = await fetch('/data/details.json');
      detailsCache.current = await res.json();
    }
    setDetail(detailsCache.current[node.id]);
  }

  const readout = hover || selected;
  const polar = (deg, r) => [
    500 + r * Math.cos((deg * Math.PI) / 180),
    500 + r * Math.sin((deg * Math.PI) / 180),
  ];

  return (
    <div>
      <div className="library-grid">
        <div className="circle-box">
          <svg viewBox="-95 -95 1190 1190" role="group"
            aria-label={`Circular library of ${nodes.length} philosophers, coloured by bloc`}>
            {[185, 257, 329, 401, 472].map((r) => (
              <circle key={r} className="ring-line" cx="500" cy="500" r={r} />
            ))}
            {sectors.map((s) => {
              const SHORT = {
                'Ancient Mediterranean': ['ANCIENT', 'MEDITERRANEAN'],
                'South Asia': ['SOUTH ASIA'],
                'East Asia': ['EAST ASIA'],
                'Southeast Asia & Pacific': ['SE ASIA', '& PACIFIC'],
                'Islamic & West Asian world': ['ISLAMIC &', 'WEST ASIAN'],
                Africa: ['AFRICA'],
                Europe: ['EUROPE'],
                'North America': ['NORTH', 'AMERICA'],
                'Latin America & Caribbean': ['LATIN AMERICA', '& CARIBBEAN'],
              };
              const mid = (s.a0 + s.a1) / 2;
              let rot = ((mid + 90 + 180) % 360 + 360) % 360 - 180;
              if (rot > 90) rot -= 180;
              if (rot < -90) rot += 180;
              const [lx, ly] = polar(mid, 518);
              const lines = SHORT[s.bloc] || [s.bloc.toUpperCase()];
              return (
                <text key={`label-${s.bloc}`} className="sector-label" fill={s.color}
                  transform={`translate(${lx} ${ly}) rotate(${rot})`}>
                  {lines.map((line, i) => (
                    <tspan key={line} x="0" dy={i === 0 ? (lines.length > 1 ? -4 : 6) : 20}>{line}</tspan>
                  ))}
                </text>
              );
            })}
            {sectors.map((s) => {
              const [x1, y1] = polar(s.a0 - 0.8, 185);
              const [x2, y2] = polar(s.a0 - 0.8, 472);
              return <line key={s.bloc} className="sector-line" x1={x1} y1={y1} x2={x2} y2={y2} />;
            })}
            {nodes.map((n) => (
              <g key={n.id}
                className={`node${filtering && !matches(n) ? ' dim' : ''}${selected?.id === n.id ? ' selected' : ''}`}
                tabIndex={0} role="button"
                aria-label={`${n.name}, ${n.dates}, ${n.tradition}`}
                onMouseEnter={() => setHover(n)} onMouseLeave={() => setHover(null)}
                onFocus={() => setHover(n)} onBlur={() => setHover(null)}
                onClick={() => open(n)}
                onKeyDown={(e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); open(n); } }}>
                <title>{n.name} · {n.dates}</title>
                <circle className="dot" cx={n.x} cy={n.y} r="10"
                  fill={colourMode === 'bloc' ? colorOf[n.bloc] : FSTATUS[n.fstatus][1]} />
              </g>
            ))}
            <text className="centre-name" x="500" y="500" fontSize="86">{nodes.length}</text>
            <text className="centre-sub" x="500" y="536" fontSize="17">philosophers</text>
            <text className="centre-sub" x="500" y="562" fontSize="13">earlier nearer the centre</text>
          </svg>
          <div className="hover-readout" aria-live="polite">
            {readout ? (
              <>
                <span className="who">{readout.name}</span>{' '}
                <span className="what">
                  {readout.dates} · {readout.tradition} · {readout.bloc}
                  {readout.rank ? ` · greatest rank ${readout.rank}` : ''}
                </span>
              </>
            ) : (
              <span className="what">Point at a point to name it. Press it to open the philosopher.</span>
            )}
          </div>
          <div className="colour-toggle" role="group" aria-label="Colour the circle by">
            <span className="label">Colour by</span>
            <button type="button" aria-pressed={colourMode === 'bloc'}
              onClick={() => setColourMode('bloc')}>Bloc</button>
            <button type="button" aria-pressed={colourMode === 'fstatus'}
              onClick={() => setColourMode('fstatus')}>Formalisation status</button>
          </div>
          {colourMode === 'fstatus' ? (
            <ul className="legend">
              {Object.entries(FSTATUS).map(([k, [label, color]]) => (
                <li key={k}>
                  <button type="button" aria-pressed={f.fstatus === k}
                    onClick={() => setF((v) => ({ ...v, fstatus: v.fstatus === k ? 'all' : k }))}>
                    <span className="swatch" style={{ background: color }} />
                    {label} <span className="n">{nodes.filter((n) => n.fstatus === k).length}</span>
                  </button>
                </li>
              ))}
            </ul>
          ) : (
          <ul className="legend">
            {sectors.map((s) => (
              <li key={s.bloc}>
                <button type="button" aria-pressed={f.bloc === s.bloc}
                  onClick={() => setF((v) => ({ ...v, bloc: v.bloc === s.bloc ? 'all' : s.bloc }))}>
                  <span className="swatch" style={{ background: s.color }} />
                  {s.bloc} <span className="n">{s.count}</span>
                </button>
              </li>
            ))}
          </ul>
          )}
        </div>

        <aside className="panel" aria-live="polite">
          {!selected && (
            <>
              <span className="label">The library</span>
              <h3>One point, one life</h3>
              <p>
                Every one of the {nodes.length} philosophers is a point in the circle,
                coloured by bloc and placed by era within it. Filter below and the rest
                of the circle dims; press a point and the philosopher opens here — texts,
                corpus status, lawful sources, and the arguments mapped for formalisation.
              </p>
              <p className="meta">
                Colour is a finding aid, not a claim: blocs are derived from the region
                field by documented rules, and a life that crossed worlds sits where it
                is first named. The method section says exactly how.
              </p>
            </>
          )}
          {selected && (
            <>
              <span className="label">{selected.bloc}</span>
              <h3>{selected.name}</h3>
              <p className="meta">{selected.dates} · {selected.region} · {selected.tradition}</p>
              {!detail && <p className="meta">Opening…</p>}
              {detail && (
                <>
                  <dl className="facts">
                    <dt>Greatest rank</dt><dd>{detail.rank ?? 'outside the 500'}</dd>
                    <dt>Formalisation</dt><dd>{detail.type} · {detail.load} interpretation load</dd>
                    <dt>Status tier</dt><dd>{detail.formalisation.status}
                      {' '}({detail.formalisation.proved} proved · {detail.formalisation.statement} statement
                      {detail.formalisation.pending !== null ? ` · ${detail.formalisation.pending} pending` : ''})</dd>
                    <dt>Source language</dt><dd>{detail.language}</dd>
                    <dt>PD translation</dt><dd>{detail.publicDomainTranslation}</dd>
                    <dt>Provenance</dt>
                    <dd>
                      {detail.inGreatest500 ? 'in greatest 500' : 'not in greatest 500'} ·{' '}
                      {detail.inFormalisationMap ? 'in formalisation map' : 'not in formalisation map'}
                    </dd>
                  </dl>
                  <h4 className="label">Formalisable arguments</h4>
                  <ul>{detail.arguments.map((a) => {
                    const rec = detail.formalisation.arguments?.find((r) => r.argument === a);
                    return <li key={a}>{a}
                      <span className="status">{rec ? rec.status : detail.formalisation.status}</span></li>;
                  })}</ul>
                  <h4 className="label">Key texts — corpus status</h4>
                  <ul>
                    {detail.texts.map((t, i) => (
                      <li key={i}>
                        {t.sourceUrl
                          ? <a href={t.sourceUrl} target="_blank" rel="noreferrer">{t.title}</a>
                          : t.title}
                        <span className="status">
                          {STATUS_LABELS[t.status] || t.status}
                          {t.translator ? ` · trans. ${t.translator}` : ''}
                          {t.licence ? ` · ${t.licence}` : ''}
                        </span>
                      </li>
                    ))}
                  </ul>
                  <a className="fullpage" href={`/philosophers/${detail.id}/`}>Full page →</a>
                </>
              )}
            </>
          )}
        </aside>
      </div>

      <div className="filters">
        <div className="row">
          <label><span className="label">Search by name</span>
            <input type="search" value={f.q} onChange={set('q')} placeholder="e.g. Nagarjuna" /></label>
          <label><span className="label">Bloc</span>
            <select value={f.bloc} onChange={set('bloc')}>
              <option value="all">All blocs</option>
              {sectors.map((s) => <option key={s.bloc} value={s.bloc}>{s.bloc} ({s.count})</option>)}
            </select></label>
          <label><span className="label">Tradition / school</span>
            <input list="traditions" value={f.tradition} onChange={set('tradition')} placeholder="e.g. Nyaya" />
            <datalist id="traditions">{traditions.map((t) => <option key={t} value={t} />)}</datalist></label>
          <label><span className="label">Era</span>
            <select value={f.era} onChange={set('era')}>
              <option value="all">All eras</option>
              {eras.map((e) => <option key={e} value={e}>{e}</option>)}
            </select></label>
          <label><span className="label">Formalisation type</span>
            <select value={f.type} onChange={set('type')}>
              <option value="all">All types</option>
              {['argument', 'rule-system', 'formal-system', 'dialogue-argument'].map((t) =>
                <option key={t} value={t}>{t}</option>)}
            </select></label>
          <label><span className="label">Interpretation load</span>
            <select value={f.load} onChange={set('load')}>
              <option value="all">Any load</option>
              {['low', 'medium', 'high'].map((t) => <option key={t} value={t}>{t}</option>)}
            </select></label>
          <label><span className="label">Greatest-rank band</span>
            <select value={f.rank} onChange={set('rank')}>
              {RANK_BANDS.map(([v, l]) => <option key={v} value={v}>{l}</option>)}
            </select></label>
          <label><span className="label">Corpus status (any text)</span>
            <select value={f.status} onChange={set('status')}>
              <option value="all">Any status</option>
              {Object.entries(STATUS_LABELS).map(([v, l]) => <option key={v} value={v}>{l}</option>)}
            </select></label>
          <label><span className="label">Formalisation status</span>
            <select value={f.fstatus} onChange={set('fstatus')}>
              <option value="all">Any tier</option>
              {Object.entries(FSTATUS).map(([v, [l]]) => <option key={v} value={v}>{l}</option>)}
            </select></label>
          <button type="button" className="reset"
            onClick={() => setF({ q: '', bloc: 'all', era: 'all', type: 'all', load: 'all', rank: 'all', status: 'all', tradition: '', fstatus: 'all' })}>
            Reset
          </button>
          <span className="match-count">{matchCount} of {nodes.length} lit</span>
        </div>
      </div>
    </div>
  );
}
