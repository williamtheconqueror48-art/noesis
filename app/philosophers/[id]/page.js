import details from '../../../data/details.json';

export function generateStaticParams() {
  return Object.keys(details).map((id) => ({ id }));
}

export async function generateMetadata({ params }) {
  const { id } = await params;
  const p = details[id];
  return {
    title: `${p.name} — NOESIS`,
    description: `${p.name} (${p.dates}), ${p.tradition}. Key texts, corpus status, lawful sources and formalisable arguments.`,
    openGraph: { images: [{ url: '/og.png', width: 1200, height: 630, alt: 'NOESIS' }] },
    twitter: { card: 'summary_large_image', images: ['/og.png'] },
  };
}

const STATUS_LABELS = {
  ARCHIVED_TEXT: 'Archived text',
  ARCHIVED_PDF: 'Archived PDF',
  ARCHIVED_HTML: 'Archived HTML',
  METADATA_ONLY_COPYRIGHT: 'Metadata only (copyright)',
  NO_LAWFUL_EDITION_FOUND: 'No lawful edition found',
  LOST_OR_FRAGMENTARY: 'Lost or fragmentary',
  WALL: 'Behind a wall',
};

export default async function PhilosopherPage({ params }) {
  const { id } = await params;
  const p = details[id];
  return (
    <main className="wrap detail">
      <a className="back" href="/#library">← The circular library</a>
      <h1>{p.name}</h1>
      <p className="meta" style={{ color: 'var(--muted)', fontSize: 20, marginTop: 0 }}>
        {p.dates} · {p.region} · {p.tradition} · {p.bloc}
      </p>

      <div className="numbers" style={{ borderTop: '1px solid var(--hairline)' }}>
        <div><span className="bignum">{p.rank ?? '—'}</span>
          <p>{p.rank ? 'greatest-500 rank' : 'outside the greatest 500'}</p></div>
        <div><span className="bignum">{p.texts.length}</span><p>key texts accounted</p></div>
        <div><span className="bignum">{p.arguments.length}</span><p>formalisable arguments mapped</p></div>
      </div>

      <section className="block" style={{ paddingTop: 40 }}>
        <span className="label">Formalisable arguments</span>
        <h2 style={{ fontSize: 36 }}>{p.type} · {p.load} interpretation load</h2>
        <p className="mono">
          status tier: {p.formalisation.status} · {p.formalisation.proved} proved ·{' '}
          {p.formalisation.statement} statement
          {p.formalisation.pending !== null ? ` · ${p.formalisation.pending} pending` : ''}
        </p>
        <ul className="plain" style={{ fontSize: 19 }}>
          {p.arguments.map((a) => {
            const rec = p.formalisation.arguments?.find((r) => r.argument === a);
            return (
              <li key={a}>{a}{' '}
                <span className="mono" style={{ color: 'var(--muted)', fontSize: 13 }}>
                  [{rec ? rec.status : p.formalisation.status}]
                </span>
              </li>
            );
          })}
        </ul>
        <p>
          These are mapped, not yet formalised here: a formalisation would state premises
          and a reading explicitly, and Lean&rsquo;s kernel would check that the conclusion
          follows from them — never that the premises are true or the reading faithful.
        </p>
      </section>

      <section className="block" style={{ paddingTop: 24 }}>
        <span className="label">Key texts — corpus status and lawful sources</span>
        <h2 style={{ fontSize: 36 }}>What survives, and where to read it lawfully</h2>
        <table className="account">
          <thead><tr><th>Text</th><th>Edition / licence</th><th>Corpus status</th><th>Formalisation record</th></tr></thead>
          <tbody>
            {p.texts.map((t, i) => (
              <tr key={i}>
                <td>
                  {t.sourceUrl
                    ? <a href={t.sourceUrl} target="_blank" rel="noreferrer">{t.title}</a>
                    : t.title}
                  {t.translator && <><br /><span style={{ color: 'var(--muted)' }}>trans. {t.translator}</span></>}
                </td>
                <td>
                  {t.edition}
                  {t.licence && <><br /><span className="mono">{t.licence}</span></>}
                </td>
                <td><span className="mono">{STATUS_LABELS[t.status] || t.status}</span></td>
                <td><span className="mono">
                  {p.formalisation.texts?.find((r) => r.argument === t.title)?.status
                    || p.formalisation.status}
                </span></td>
              </tr>
            ))}
          </tbody>
        </table>
        <p>
          Source language: {p.language}. Public-domain translation:{' '}
          {p.publicDomainTranslation}. Provenance:{' '}
          {p.inGreatest500 ? 'in the greatest 500' : 'not in the greatest 500'};{' '}
          {p.inFormalisationMap ? 'in the formalisation map' : 'not in the formalisation map'}.
          This page serves metadata and lawful source links only; it does not host the texts.
        </p>
      </section>
    </main>
  );
}
