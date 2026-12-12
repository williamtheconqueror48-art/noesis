# Sources and editions

Snapshot: 2026-12-12. Dataset inputs (read-only, not modified):

- `~/workspace/philosophers-500/merged-philosophers.csv` — 634 philosophers,
  1,822 dataset arguments, formalisation type and interpretation load.
- `~/workspace/philosophers-corpus/corpus-index.csv` — 1,334 text rows,
  each with edition, translator, licence basis and corpus status.
  Per-text edition/licence data is carried into every generated
  `TextRecord`; see `status.json` `per_text` map.
- `~/workspace/philosophers-corpus/texts/` — archived lawful texts
  (592 ARCHIVED_TEXT + 15 ARCHIVED_HTML + 10 ARCHIVED_PDF rows).
  The formalisation does not copy corpus texts.

Copyright/metadata-only rows (472), no-lawful-edition rows (210),
lost/fragmentary rows (34) and the 1 WALL row are inventoried from
lawful metadata/scholarship only. No pirated copies are used or
sought; argument extraction for those rows waits for a lawful
edition route or proceeds explicitly from scholarship, marked as such.

## Hand-deepened cores: editions used

- Plato, *Crito* — Benjamin Jowett translation (public domain),
  Project Gutenberg eBook #1657. Not in the corpus index
  (Plato rows there are *Republic*, *Phaedo*, *Theaetetus*);
  recorded in `status.json` under `extra_texts_not_in_corpus_index`.
  Stephanus numbers (48b–54e) supplied as locators; Jowett's
  Gutenberg text does not print them.
- Plato, *Apology* — Benjamin Jowett translation (public domain),
  Project Gutenberg eBook #1656. Likewise extra to the corpus
  index; Stephanus 20c–23b as locators. Note: Jowett's Socrates
  says "I know that I have no wisdom, small or great" (21b) and
  "I neither know nor think that I know" (21d); the slogan
  "I know that I know nothing" is not his wording there, and the
  formalisation models the structure, not the slogan.
- Aristotle, *Prior Analytics* — corpus edition: Owen (1853)
  Organon vol. 1, public domain, archived text.
- Other proved cores (Chrysippus, Boole, Frege, Russell, Tarski,
  Turing, al-Khwarizmi, Descartes, Anselm, Epicurus) formalise
  argument structures at the level stated in each file; where the
  corpus row is metadata-only or the transmission fragmentary
  (Chrysippus), the file says so. No core claims a fresh
  translation; translation/reading choices are flagged
  INTERPRETATION in code.
