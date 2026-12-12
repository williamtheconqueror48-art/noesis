# NOESIS

634 philosophers, their texts accounted for, their arguments mapped for
formalisation in Lean — presented as a circular library, not a timeline.

![The circular library — all 634 philosophers](docs/screenshot-desktop-library.png)

*Interim local screenshots (desktop hero, desktop library, mobile library)
live in `docs/`. Coordinator: replace with the final live screenshot at
deploy. Repository: https://github.com/williamtheconqueror48-art/noesis —
set `NEXT_PUBLIC_SITE_URL` to the live origin so og/twitter images resolve
absolutely.*

## Run it

```sh
npm install
npm run ingest   # bake data/*.json + public/data/details.json from the CSVs
npm run dev      # local development
npm run build    # production build (fully static export into out/)
```

No database is used, deliberately: the data changes only when a new corpus
snapshot is ingested, so everything is baked to static JSON at build time.
There is no Neon (or any server) dependency to justify.

## Data

Two source CSVs (semicolon-delimited), read by `scripts/ingest.mjs`:

- `../philosophers-500/merged-philosophers.csv` — 634 philosophers: dates,
  region, tradition/school, key texts, formalisable arguments, formalisation
  type, interpretation load, source language, public-domain translation flag,
  provenance flags, greatest-500 rank.
- `../philosophers-corpus/corpus-index.csv` — 1,334 text rows: edition,
  translator, licence basis, status (`ARCHIVED_TEXT` / `ARCHIVED_PDF` /
  `ARCHIVED_HTML`, `METADATA_ONLY_COPYRIGHT`, `NO_LAWFUL_EDITION_FOUND`,
  `LOST_OR_FRAGMENTARY`, `WALL`), lawful source URL.

Paths can be overridden with `NOESIS_PHILOSOPHERS_CSV` and
`NOESIS_CORPUS_CSV`. Ingestion records the snapshot date and all tallies in
`data/summary.json`; the site labels its numbers with that date. Re-running
ingestion refreshes the snapshot.

Only metadata, argument labels, statuses and lawful source links are baked
or served. No corpus text is read, copied or hosted; `local_path`, hashes
and sizes from the corpus index are deliberately dropped during ingestion.

## Design

- **Centrepiece: the circular coloured library.** All 634 philosophers are
  points in one circle. Each bloc owns an angular sector proportional to its
  count; inside a sector, dots fill concentric rows from the centre outward
  in era order (earlier lives nearer the middle). There is no timeline and
  no horizontal visual representation anywhere on the site — a circle, not
  a relay race.
- **SVG, not canvas.** 634 nodes is trivial for the DOM, and SVG gives every
  philosopher a real focusable, tappable, named element. Canvas would need
  hand-built hit-testing and a parallel accessibility layer. Node positions
  are baked by the ingestion script, so the node count and geometry are
  verifiable from `data/library.json` alone (634 nodes, minimum centre
  distance ≈ 27 viewBox units, dot radius 10).
- **Interaction.** Hover/focus names a philosopher ("Point at a point to
  name it"); click/tap/Enter opens the detail panel (full details fetched
  lazily from `public/data/details.json`); every philosopher also has a
  static page at `/philosophers/<id>/`. Filters — search by name, bloc,
  tradition/school, era, formalisation type, interpretation load,
  greatest-rank band, corpus status — dim the rest of the circle.
- **Bloc mapping** (derived in `scripts/ingest.mjs`, documented there):
  region first, first-named region wins for multi-region lives, tradition
  and source language as fallback. Ancient Greek/Roman/Byzantine worlds are
  their own bloc; al-Andalus sits with the Islamic & West Asian world by
  tradition; post-600 Egypt/Morocco/Algeria likewise; modern Australia and
  Aotearoa sit in Southeast Asia & Pacific by geography. Snapshot counts:
  Ancient Mediterranean 73, South Asia 95, East Asia 74, Southeast Asia &
  Pacific 26, Islamic & West Asian world 67, Africa 33, Europe 209,
  North America 35, Latin America & Caribbean 22. Nothing was left unplaced.
- **Era** is a placement heuristic: first year in the recorded dates
  (birth/floruit as given, BCE honoured), else a named century, else
  "Unknown" (1 philosopher). It is labelled as such on the site.
- **Editorial system**, after leanvidhan.kuber.studio: warm paper
  (`#faf6ee` / ink `#1d1c20`), dark (`#0f1013` / `#ece9e2`) via
  `light-dark()`, hairline rules, big serif numbers, "Point at…"
  affordances, proved-vs-read honesty, method and limits in the open.
  Fonts (SIL OFL, via Google Fonts): Tiro Devanagari Hindi for headlines
  and body, Anek Latin for UI labels, Fira Code for mono/data. No gradients,
  no glassmorphism, no badges.

## Formalisation status (all 634, depth tiers)

Formalisation covers the entire dataset in three depth tiers: **proved**
(kernel-checked derivation), **statement** (formal statement written, proof
pending), **pending** (mapped only). Ingestion reads
`formalisation/status.json` if the formalisation leg has published it,
falling back to the coordinator-edited `data/formalisation-status.json`,
and bakes the normalised result to `data/formalisation.json`. Expected
schema (the normaliser is tolerant of naming variants):

```json
{
  "snapshotDate": "YYYY-MM-DD",
  "toolchain": "leanprover/lean4:vX.Y.Z",
  "counts": { "proved": 0, "statement": 0, "pending": 1822 },
  "perPhilosopher": {
    "1": { "status": "proved", "proved": 2, "statement": 1, "pending": 1,
           "arguments": [{ "argument": "…", "status": "proved" }],
           "texts": [{ "argument": "Prior Analytics", "status": "proved" }] }
  },
  "provedCores": [
    { "philosopher": "Aristotle", "argument": "…", "status": "checked",
      "reading": "…", "premises": ["…"], "theorem": "theorem …", "code": "…" }
  ]
}
```

Everything is data-driven from that file: homepage tier counts, the
circle's formalisation colouring/filter, per-philosopher and per-argument
status in panel and detail pages, and the proved-cores showcase. As baked
(2026-12-12) `formalisation/status.json` did not yet exist, so all 1,822
arguments show as pending and the site claims **0** checked proofs. The
coordinator refreshes by dropping in `status.json`, re-running
`npm run ingest`, and rebuilding — no code change needed.

## Licence

MIT — see `LICENSE`. The underlying texts remain their editions'; this site
links lawful sources and hosts no copyright text.
