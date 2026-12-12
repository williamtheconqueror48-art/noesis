import Library from '../components/Library';
import Showcase from '../components/Showcase';
import library from '../data/library.json';

const s = library.summary;
const STATUS_ROWS = [
  ['ARCHIVED_TEXT', 'Archived as text', 'A lawful edition was found and archived in the corpus. This site links the source edition; it does not re-host the text.'],
  ['ARCHIVED_PDF', 'Archived as PDF', 'As above, in PDF form.'],
  ['ARCHIVED_HTML', 'Archived as HTML', 'As above, in HTML form.'],
  ['METADATA_ONLY_COPYRIGHT', 'Metadata only — in copyright', 'The text exists and is identified, but no lawful open edition was acquired. We record that it exists and stop there.'],
  ['NO_LAWFUL_EDITION_FOUND', 'No lawful edition found', 'Searched; no lawful open or public-domain edition located. Recorded as a gap, not filled with a pirated copy.'],
  ['LOST_OR_FRAGMENTARY', 'Lost or fragmentary', 'The work does not survive whole, or at all. What is formalisable is what the fragments and testimonia support.'],
  ['WALL', 'Behind a wall', 'An edition exists behind a paywall or access wall that was not bypassed.'],
];

export default function Home() {
  return (
    <main>
      <div className="wrap hero">
        <div className="hero-grid">
        <div>
        <span className="label">NOESIS · νόησις — the act of thinking</span>
        <h1>{s.philosophers} philosophers.<br />Their arguments,<br />made <em>checkable</em>.</h1>
        <p className="lede">
          Philosophy&rsquo;s arguments have been argued about for two and a half millennia
          in ordinary language, where a disagreement about what follows can hide inside a
          disagreement about what was said. NOESIS maps the texts and arguments of{' '}
          {s.philosophers} philosophers so they can be formalised in Lean — written as
          premises and rules a computer kernel can check, step by step, with the reading
          stated in the open where anyone can dispute it. It is a long-horizon
          programme — a detailed formalisation of human thought, every text row and
          every argument accounted for — and this page is its public progress surface:
          the counts below are the whole of the claim, snapshot-dated, with the gaps
          printed at the same size as the achievements.
        </p>
        </div>
        <figure>
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src="/featured.png" alt="NOESIS featured image" />
          <figcaption>
            <span className="label">Point at a point in the library below to read it</span>
            <span className="label">Snapshot {s.snapshotDate}</span>
          </figcaption>
        </figure>
        </div>
        <div className="numbers">
          <div><span className="bignum">{s.philosophers}</span>
            <p>philosophers in the circle, each one point</p></div>
          <div><span className="bignum">{s.corpusRows.toLocaleString('en-IN')}</span>
            <p>key texts accounted for, one corpus row each</p></div>
          <div><span className="bignum">{s.archived}</span>
            <p>texts archived from lawful editions in the snapshot</p></div>
          <div><span className="bignum">{s.argumentCount.toLocaleString('en-IN')}</span>
            <p>formalisable arguments mapped, typed and load-rated</p></div>
        </div>
      </div>

      <section className="block" id="library">
        <div className="wrap wide">
          <span className="label">The circular library</span>
          <h2>All {s.philosophers}, in one circle</h2>
          <p>
            There is no timeline here, deliberately. A line from Thales to the present
            quietly teaches that philosophy is a relay race run mostly in Europe. A circle
            teaches something truer: many worlds thinking at once. Each bloc owns a sector
            sized by its count; inside a sector, earlier lives sit nearer the centre.
            Colour is a finding aid, not a verdict — the method section gives the exact
            rules, and every philosopher&rsquo;s page shows the region and tradition the
            colour was derived from.
          </p>
          <Library nodes={library.nodes} sectors={library.sectors} />
        </div>
      </section>

      <section className="block" id="what">
        <div className="wrap">
          <span className="label">What NOESIS is</span>
          <h2>Depth and breadth, neither traded</h2>
          <p>
            Breadth: complete accounting — {s.philosophers} philosophers, every one of
            the {s.corpusRows.toLocaleString('en-IN')} text rows, every one of the{' '}
            {s.argumentCount.toLocaleString('en-IN')} arguments inventoried, nothing
            dropped to make the picture cleaner. Depth: substantive reading behind the
            inventory, a library that carries real information in its geometry, and
            genuine proof status surfaced per philosopher and per argument. The progress
            surface shows both dimensions honestly, because either one alone would be a
            way of lying.
          </p>
          <div className="cols">
            <div>
              <span className="label">The roster</span>
              <h3>{s.inGreatest500} + {s.philosophers - s.inGreatest500}</h3>
              <p>
                The circle merges a greatest-500 roster with {s.philosophers - s.inGreatest500}{' '}
                further philosophers from the formalisation map, for {s.philosophers} in all.
                Provenance is shown on every page: who is in which list is data, not
                decoration, and &ldquo;greatest&rdquo; is a ranking we inherited and display,
                not a judgement this site defends.
              </p>
            </div>
            <div>
              <span className="label">The corpus</span>
              <h3>{s.corpusRows.toLocaleString('en-IN')} texts, accounted</h3>
              <p>
                Every key text of every philosopher has a corpus row: edition, translator,
                licence basis, status, and a link to the lawful source where one exists.
                Accounted is the honest word. {s.archived} are archived; the rest are
                recorded as what they are — in copyright, unfindable lawfully, lost — rather
                than silently dropped to make the collection look complete.
              </p>
            </div>
            <div>
              <span className="label">The map</span>
              <h3>{s.argumentCount.toLocaleString('en-IN')} arguments</h3>
              <p>
                Each philosopher carries their formalisable arguments, each typed —{' '}
                <span className="mono">argument</span> ({s.types.argument}),{' '}
                <span className="mono">rule-system</span> ({s.types['rule-system']}),{' '}
                <span className="mono">formal-system</span> ({s.types['formal-system']}),{' '}
                <span className="mono">dialogue-argument</span> ({s.types['dialogue-argument']})
                — and rated for interpretation load: how much contested reading stands
                between the text and a formal statement. {s.loads.low} philosophers are low
                load, {s.loads.medium} medium, {s.loads.high} high. The high-load ones are
                where formalisation will earn its keep, and where it must be most careful.
              </p>
            </div>
          </div>
        </div>
      </section>

      <section className="block" id="formalising">
        <div className="wrap">
          <span className="label">What formalising means</span>
          <h2>Arguments and rules, not words</h2>
          <p>
            Formalising a philosopher is not translating their sentences into code, and it
            is not claiming the computer has understood them. It is taking one argument —
            the syllogistic, the categorical imperative as a universalisation test,
            rectification of names as name–role fit — and writing down, explicitly, the
            premises it needs, the definitions it uses, and the steps by which the
            conclusion is supposed to follow. Lean&rsquo;s kernel then checks the derivation:
            that the conclusion really does follow from those premises, under that reading,
            with no step smuggled in.
          </p>
          <div className="cols">
            <div>
              <span className="label">What the kernel checks</span>
              <h3>That it follows</h3>
              <ul className="plain">
                <li>Every derivation step, against the stated premises and definitions.</li>
                <li>That a rule-system is consistent, or exactly where it breaks.</li>
                <li>That a claimed counterexample really is one.</li>
                <li>All cases at once, where a human reader checks the cases they imagine.</li>
              </ul>
            </div>
            <div>
              <span className="label">What it never checks</span>
              <h3>That it is true, or faithful</h3>
              <ul className="plain">
                <li>Whether the premises are true. A valid derivation from false premises is still valid, and still checked.</li>
                <li>Whether the reading is the philosopher&rsquo;s. That is interpretation, and it stays contestable — which is why the reading is published beside the code.</li>
                <li>Whether the translation is right. A formalisation is of a reading of a translation of a text, and each layer is named.</li>
              </ul>
            </div>
          </div>
          <p>
            This is the whole value of the exercise, and its whole limit. Ordinary-language
            commentary lets a weak step hide inside a strong paragraph. Formalisation
            forces every step into the open, where the disagreement can finally be about
            the right thing: not &ldquo;does it follow?&rdquo; — the kernel settles that — but
            &ldquo;are these the premises, is this the reading?&rdquo; That argument is philosophy,
            and it gets sharper, not smaller, when the logic is checked.
          </p>
        </div>
      </section>

      <section className="block" id="proved">
        <div className="wrap">
          <span className="label">Proved, and only read</span>
          <h2>What is proved, and what is only read</h2>
          <div className="cols">
            <div>
              <span className="bignum">{s.formalisation.counts.proved.toLocaleString('en-IN')}</span>
              <h3>Arguments at proved tier, as of {s.formalisation.snapshotDate || s.snapshotDate}</h3>
              <p>
                {s.formalisation.checked
                  ? 'Kernel-checked derivations, counted from the formalisation status data — not estimated, not rounded up.'
                  : 'Derivations written to kernel standard, counted from the formalisation status data. The kernel build is recorded as not yet checked, so no kernel-checked proof is claimed here until it has been.'} A further{' '}
                {s.formalisation.counts.statement.toLocaleString('en-IN')} arguments sit at
                statement tier (formal statement written, proof pending) and{' '}
                {s.formalisation.counts.pending.toLocaleString('en-IN')} are pending, of{' '}
                {s.formalisation.argumentsIdentified.toLocaleString('en-IN')} arguments
                identified in all.
              </p>
            </div>
            <div>
              <span className="bignum">{s.argumentCount.toLocaleString('en-IN')}</span>
              <h3>Arguments read and mapped</h3>
              <p>
                The map — which arguments exist, of what type, at what interpretation load —
                is reading, done by people and recorded as data. No kernel has checked it.
                It can be wrong about a philosopher in ways only another reader will catch,
                and the site is built so that reader can: every claim sits next to the texts
                and sources it came from.
              </p>
            </div>
          </div>
        </div>
      </section>

      <section className="block" id="core">
        <div className="wrap">
          <span className="label">Formalisation progress</span>
          <h2>Every argument, by tier</h2>
          <Showcase />
        </div>
      </section>

      <section className="block" id="numbers">
        <div className="wrap">
          <span className="label">The numbers, with their date</span>
          <h2>{s.corpusRows.toLocaleString('en-IN')} texts, accounted — snapshot {s.snapshotDate}</h2>
          <p>
            These tallies are a snapshot of the corpus index on {s.snapshotDate}, baked into
            this site by its ingestion script. They will age. When the corpus moves, the
            script is re-run and the date changes; until then, read every number here as
            &ldquo;as of {s.snapshotDate}&rdquo;.
          </p>
          <table className="account">
            <thead><tr><th>Coverage</th><th>Accounting</th><th style={{ textAlign: 'right' }}>Count</th></tr></thead>
            <tbody>
              <tr><td><strong>Philosophers</strong></td><td>Every point in the circle.</td>
                <td className="n">{s.philosophers}</td></tr>
              <tr><td><strong>Text rows</strong></td><td>Every key text, one corpus row each, status below.</td>
                <td className="n">{s.corpusRows.toLocaleString('en-IN')}</td></tr>
              <tr><td><strong>Arguments identified</strong></td><td>{s.argumentCount.toLocaleString('en-IN')} from the dataset across all {s.philosophers}{s.formalisation.extraArguments ? `, plus ${s.formalisation.extraArguments} hand-deepened` : ''}.</td>
                <td className="n">{s.formalisation.argumentsIdentified.toLocaleString('en-IN')}</td></tr>
              <tr><td><strong>Proved tier</strong></td><td>{s.formalisation.checked ? 'Kernel-checked derivations' : 'Derivations written; kernel check pending'} (formalisation snapshot {s.formalisation.snapshotDate || s.snapshotDate}).</td>
                <td className="n">{s.formalisation.counts.proved.toLocaleString('en-IN')}</td></tr>
              <tr><td><strong>Statement</strong></td><td>Formal statement written, proof pending.</td>
                <td className="n">{s.formalisation.counts.statement.toLocaleString('en-IN')}</td></tr>
              <tr><td><strong>Pending</strong></td><td>Mapped, awaiting formalisation.</td>
                <td className="n">{s.formalisation.counts.pending.toLocaleString('en-IN')}</td></tr>
            </tbody>
          </table>
          <table className="account">
            <thead><tr><th>Status</th><th>What it means</th><th style={{ textAlign: 'right' }}>Texts</th></tr></thead>
            <tbody>
              {STATUS_ROWS.map(([code, label, meaning]) => (
                <tr key={code}>
                  <td><strong>{label}</strong><br /><span className="mono">{code}</span></td>
                  <td>{meaning}</td>
                  <td className="n">{(s.corpusStatuses[code] || 0).toLocaleString('en-IN')}</td>
                </tr>
              ))}
              <tr>
                <td><strong>Total accounted</strong></td>
                <td>Every key text of every philosopher in the circle.</td>
                <td className="n">{s.corpusRows.toLocaleString('en-IN')}</td>
              </tr>
            </tbody>
          </table>
          <div className="cols">
            <div>
              <span className="label">By bloc</span>
              <h3>The circle, counted</h3>
              <ul className="plain">
                {s.blocs.map((b) => (
                  <li key={b.bloc}>{b.bloc} — <span className="mono">{b.count}</span></li>
                ))}
              </ul>
            </div>
            <div>
              <span className="label">By era</span>
              <h3>Earlier nearer the centre</h3>
              <ul className="plain">
                {Object.entries(s.eras).map(([era, n]) => (
                  <li key={era}>{era} — <span className="mono">{n}</span></li>
                ))}
              </ul>
              <p>
                Era is derived from the first year in each philosopher&rsquo;s recorded dates
                — birth or floruit as given — so it is a placement device, not a chronology
                anyone should cite.
              </p>
            </div>
          </div>
        </div>
      </section>

      <section className="block" id="method">
        <div className="wrap">
          <span className="label">Method and limits</span>
          <h2>How this was made, and where it stops</h2>
          <div className="cols">
            <div>
              <span className="label">Interpretation</span>
              <h3>Every formalisation is a reading</h3>
              <p>
                There is no view from nowhere. Choosing premises is already interpretation,
                which is why each philosopher is rated for interpretation load and why the
                reading must be published beside any code. A checked derivation settles
                consequence, never fidelity. Rival readings should be formalised too, and
                compared where they actually differ: in their premises.
              </p>
            </div>
            <div>
              <span className="label">Translation</span>
              <h3>Three layers, named</h3>
              <p>
                Most of these texts were not written in English. A formalisation sits on a
                reading, on a translation, on an edition. The corpus records edition and
                translator for every text, and whether a public-domain translation exists,
                so the layer a claim rests on is never hidden. Where only the original is
                archived, the site says so.
              </p>
            </div>
            <div>
              <span className="label">Copyright</span>
              <h3>Metadata and links, not texts</h3>
              <p>
                This site serves metadata, argument labels, statuses and links to lawful
                source editions. It does not host copyright text, and it does not bulk-host
                the corpus. {s.corpusStatuses.METADATA_ONLY_COPYRIGHT} texts are metadata-only
                for exactly this reason; {s.corpusStatuses.NO_LAWFUL_EDITION_FOUND} more had no
                lawful edition to link. Those gaps are recorded, not routed around.
              </p>
            </div>
            <div>
              <span className="label">Classification</span>
              <h3>Blocs are derived, openly</h3>
              <p>
                A philosopher&rsquo;s bloc is derived from their recorded region — first-named
                region wins for lives that crossed worlds — with tradition and source
                language as fallback. Ancient Greek, Roman and Byzantine worlds form their
                own bloc; al-Andalus sits with the Islamic &amp; West Asian world by
                tradition; modern Australia and Aotearoa sit in Southeast Asia &amp; Pacific
                by geography. The rules live in the ingestion script, in the open, where
                they can be argued with and changed.
              </p>
            </div>
          </div>
        </div>
      </section>
    </main>
  );
}
