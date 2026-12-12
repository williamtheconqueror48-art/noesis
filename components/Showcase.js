// Formalisation progress + proved cores + statement records. Renders
// entirely from data/formalisation.json, baked by scripts/ingest.mjs from
// formalisation/status.json (falling back to data/formalisation-status.json).
// Depth tiers across all 634: proved = derivation written to kernel standard;
// statement = formal statement written, proof pending; pending = mapped only.
// If the status data says the kernel build has not been checked yet
// (checked: false), this section says so in plain words and claims no
// kernel-checked proofs, whatever the tier counts are.
import formalisation from '../data/formalisation.json';
import summary from '../data/summary.json';

function Core({ e, checked }) {
  const label = e.status === 'proved'
    ? (checked ? 'proved · kernel-checked' : 'proved tier · kernel check pending')
    : 'statement tier · proof pending';
  return (
    <article style={{ borderTop: '1px solid var(--hairline)', paddingTop: 18, marginBottom: 34 }}>
      <span className="label">{e.philosopher} · {label}{e.sourceText ? ` · ${e.sourceText}` : ''}</span>
      <h3 style={{ fontSize: 28, fontWeight: 400, margin: '8px 0' }}>{e.argument}</h3>
      {e.premises?.length > 0 && (
        <>
          <span className="label">Premises, as stated</span>
          <ul className="plain">{e.premises.map((p) => <li key={p}>{p}</li>)}</ul>
        </>
      )}
      {e.conclusion && <p><em>Conclusion:</em> {e.conclusion}</p>}
      {e.theorems?.length > 0 && (
        <pre className="code">{e.theorems.join('\n')}</pre>
      )}
      {e.theorem && <pre className="code">{e.theorem}</pre>}
      {e.code && e.code !== e.theorem && <pre className="code">{e.code}</pre>}
      {e.note && <p>{e.note}</p>}
    </article>
  );
}

export default function Showcase() {
  const f = formalisation;
  const date = f.snapshotDate || summary.snapshotDate;
  return (
    <div>
      <div className="numbers" style={{ borderTop: '1px solid var(--hairline)', marginBottom: 28 }}>
        <div><span className="bignum">{f.counts.proved.toLocaleString('en-IN')}</span>
          <p>arguments at proved tier{f.checked ? ' — kernel-checked derivations' : ' — derivations written, kernel check pending'}</p></div>
        <div><span className="bignum">{f.counts.statement.toLocaleString('en-IN')}</span>
          <p>arguments at statement tier — formal statement written, proof pending</p></div>
        <div><span className="bignum">{f.counts.pending.toLocaleString('en-IN')}</span>
          <p>arguments pending — mapped, not yet formalised</p></div>
        <div><span className="bignum">{f.argumentsIdentified.toLocaleString('en-IN')}</span>
          <p>arguments identified in all ({f.datasetArguments.toLocaleString('en-IN')} from the dataset
            {f.extraArguments ? ` + ${f.extraArguments} hand-deepened` : ''})</p></div>
      </div>
      <p className="mono">
        formalisation snapshot {date}
        {f.toolchain ? ` · ${f.toolchain}` : ''}
        {' '}· philosophers by best tier:{' '}
        {Object.entries(f.philosophersByStatus).map(([k, v]) => `${k} ${v}`).join(' · ')}
        {f.textRowsWithRecord ? ` · text rows with a formalisation record ${f.textRowsWithRecord.toLocaleString('en-IN')}` : ''}
      </p>
      {f.present && !f.checked && (
        <div className="pending-box" style={{ marginBottom: 34 }}>
          <p>
            <strong>Kernel check pending.</strong> The {f.counts.proved} proved-tier cores
            below are written as Lean derivations from explicit premises, but the status
            data records that the kernel build has not yet been run to completion
            (checked: false{f.lastCheckedDate ? `, last checked ${f.lastCheckedDate}` : ''}).
            Until it has, this site claims no kernel-checked proofs — the tier records
            the depth of the work, not a verification that has not happened.
          </p>
        </div>
      )}
      {!f.present && f.provedCores.length === 0 && (
        <div className="pending-box">
          <p>
            <strong>Formalisation pending.</strong> The framework covers the entire
            dataset — all {summary.philosophers} philosophers, all{' '}
            {summary.argumentCount.toLocaleString('en-IN')} mapped arguments — in three
            depth tiers: proved, statement, and pending. The formalisation leg had not
            published its status file when this snapshot was baked, so every argument is
            shown as pending and this site claims no checked proofs.
          </p>
          {f.note && <p>{f.note}</p>}
        </div>
      )}
      {f.provedCores.length > 0 && (
        <>
          <h3 style={{ fontSize: 32, fontWeight: 400 }}>The proved cores</h3>
          {f.provedCores.map((e, i) => <Core key={i} e={e} checked={f.checked} />)}
        </>
      )}
      {f.statementRecords?.length > 0 && (
        <>
          <h3 style={{ fontSize: 32, fontWeight: 400 }}>At statement tier</h3>
          {f.statementRecords.map((e, i) => <Core key={i} e={e} checked={f.checked} />)}
        </>
      )}
      {f.interpretationChoices?.length > 0 && (
        <>
          <h3 style={{ fontSize: 32, fontWeight: 400 }}>Interpretation choices, on the record</h3>
          <ul className="plain">
            {f.interpretationChoices.map((c) => <li key={c}>{c}</li>)}
          </ul>
        </>
      )}
    </div>
  );
}
