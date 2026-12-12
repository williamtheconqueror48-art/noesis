#!/usr/bin/env python3
"""Generate per-philosopher Lean modules + status.json for NOESIS.

Breadth: all 634 philosophers, all 1,334 corpus text rows, all
dataset arguments (1,822) plus hand-deepened extra cores.
Depth: only arguments in OVERRIDES below are PROVED/STATEMENT;
everything else is PENDING with a stated reason. Regenerating
never promotes a record: promotion requires a hand-written
core in Noesis/Cores/ or Noesis/Statements.lean plus an
override entry naming its theorems.

Inputs (snapshot 2026-12-12):
  ~/workspace/philosophers-500/merged-philosophers.csv
  ~/workspace/philosophers-corpus/corpus-index.csv
Outputs (only under ~/workspace/noesis/formalisation/):
  Noesis/Philosophers/<PascalSlug>.lean  (634 modules)
  Noesis/AllPhilosophers.lean
  status.json
"""
import csv, json, pathlib, re, sys, unicodedata, collections

HOME = pathlib.Path.home()
BASE = HOME / "workspace/noesis/formalisation"
MERGED = HOME / "workspace/philosophers-500/merged-philosophers.csv"
CORPUS = HOME / "workspace/philosophers-corpus/corpus-index.csv"
SNAPSHOT = "2026-12-12"

def slugify(name):
    s = unicodedata.normalize("NFKD", name).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]+", "-", s).strip("-")

def pascal(slug):
    parts = [p for p in slug.split("-") if p]
    out = "".join(p[:1].upper() + p[1:] for p in parts)
    if out[:1].isdigit():
        out = "P" + out
    return out

def lean_str(s):
    return json.dumps(s, ensure_ascii=False)

def lean_list_str(items, indent="      "):
    if not items:
        return "[]"
    inner = (",\n" + indent + " ").join(lean_str(i) for i in items)
    return "[" + inner + "]"

# ------------------------------------------------------------------
# Hand-deepened overrides. PROVED entries must name checked
# theorems; STATEMENT entries name the FormalStatement record.
# `match` = dataset argument title to upgrade, or None for an
# extra argument not in the dataset rows.
# ------------------------------------------------------------------
OVERRIDES = {
 "plato": [
  {"match": None, "title": "Crito: obeying the city's law under an unjust verdict (Socrates)",
   "sourceText": "Crito (Jowett, Gutenberg #1657; not a corpus-index row)",
   "status": "proved",
   "premises": ["never do wrong (49a-b)", "implied agreement to persuade or obey (51d-52d)",
     "escape without consent neither obeys nor persuades (48b, 51e)",
     "INTERPRETATION: agreement binds despite unjust sentence (50c, load-bearing)",
     "no retaliation (49b-d)", "city as parent/educator (50d-51c)"],
   "conclusion": "Escape is not permissible for Socrates, even granting the unjust verdict; ought to remain only under explicit deontic bridge premises.",
   "notes": "Three strands proved separately; countermodel proves unjust verdict + never-do-wrong alone does not forbid escape.",
   "theorems": ["Noesis.Crito.escape_not_permissible_via_agreement",
     "Noesis.Crito.escape_not_permissible_via_no_retaliation",
     "Noesis.Crito.escape_not_permissible_via_parent",
     "Noesis.Crito.ought_to_remain",
     "Noesis.Crito.unjust_verdict_alone_does_not_forbid_escape"]},
  {"match": None, "title": "Apology: knowledge of ignorance (Socrates)",
   "sourceText": "Apology (Jowett, Gutenberg #1656; not a corpus-index row)",
   "status": "proved",
   "premises": ["both ignorant of the matter (21d)", "Socrates does not think he knows; pretender thinks he knows (21d)",
     "INTERPRETATION: factivity of knowledge-that", "artisans know craft, pretend on high matters (22d-e)",
     "INTERPRETATION bridge: recognised ignorance not outranked (23b reading)"],
   "conclusion": "Socratic advantage on the matter; domain-relative, no global superiority; oracle superlative only conditional on bridge.",
   "notes": "Consistency model for knows-that-he-does-not-know; countermodel: advantage alone consistent with pretender wiser overall.",
   "theorems": ["Noesis.Apology.slight_advantage",
     "Noesis.Apology.pretender_does_not_know_that_he_knows",
     "Noesis.Apology.knows_ignorance_excludes_knowing",
     "Noesis.Apology.advantage_is_domain_relative",
     "Noesis.Apology.pretender_not_wiser_given_bridge",
     "Noesis.Apology.knowledge_of_ignorance_consistent",
     "Noesis.Apology.advantage_alone_does_not_yield_oracle"]},
 ],
 "aristotle": [
  {"match": "Syllogistic as a formal consequence system",
   "title": "Syllogistic as a formal consequence system",
   "sourceText": "Prior Analytics", "status": "proved",
   "premises": ["INTERPRETATION: A/E/I/O as modern predicate logic; existential import explicit"],
   "conclusion": "Barbara, Celarent, Darii, Ferio valid; Darapti and conversion per accidens only with non-empty term (countermodel without).",
   "notes": "Modal/hypothetical syllogistic pending.",
   "theorems": ["Noesis.Cores.Aristotle.barbara", "Noesis.Cores.Aristotle.celarent",
     "Noesis.Cores.Aristotle.darii", "Noesis.Cores.Aristotle.ferio",
     "Noesis.Cores.Aristotle.darapti_with_nonempty_middle",
     "Noesis.Cores.Aristotle.darapti_fails_without_nonempty_middle"]},
 ],
 "chrysippus": [
  {"match": "Stoic propositional logic with indemonstrable argument forms",
   "title": "Stoic propositional logic with indemonstrable argument forms",
   "sourceText": "Logical Investigations (fragments)", "status": "proved",
   "premises": ["INTERPRETATION: conditional as material implication; fourth form exclusive disjunction explicit"],
   "conclusion": "Five indemonstrables valid under this rendering; affirming the consequent invalid (countermodel).",
   "notes": "Fragmentary transmission via later reports; Philonian vs Diodorean conditional contested.",
   "theorems": ["Noesis.Cores.chrysippus_first", "Noesis.Cores.chrysippus_second",
     "Noesis.Cores.chrysippus_third", "Noesis.Cores.chrysippus_fourth",
     "Noesis.Cores.chrysippus_fifth", "Noesis.Cores.affirming_consequent_invalid"]},
 ],
 "george-boole": [
  {"match": "Boolean algebra of classes and propositions",
   "title": "Boolean algebra of classes and propositions",
   "sourceText": "The Mathematical Analysis of Logic", "status": "proved",
   "premises": ["INTERPRETATION: classes as predicates, extensional equality, pointwise operations",
     "determinacy premise for complement involution"],
   "conclusion": "De Morgan, distributivity, complement involution for classes.",
   "notes": "Boole's non-Boolean expressions (overlapping x+y) pending, not modernised silently.",
   "theorems": ["Noesis.Cores.boole_de_morgan_union", "Noesis.Cores.boole_distributivity",
     "Noesis.Cores.boole_complement_involutive"]},
 ],
 "gottlob-frege": [
  {"match": "predicate logic with quantifiers",
   "title": "predicate logic with quantifiers",
   "sourceText": "Begriffsschrift (Concept-Script)", "status": "proved",
   "premises": ["non-empty domain, explicit"],
   "conclusion": "∀x P x yields ∃x P x only with non-emptiness; empty-domain countermodel without.",
   "notes": "Sense/reference, compositionality, logicist number pending.",
   "theorems": ["Noesis.Cores.frege_forall_to_exists_with_nonempty",
     "Noesis.Cores.frege_forall_to_exists_fails_empty"]},
 ],
 "bertrand-russell": [
  {"match": None, "title": "Russell paradox (motivation for theory of types)",
   "sourceText": "Principia Mathematica (with Alfred North Whitehead)", "status": "proved",
   "premises": ["INTERPRETATION: membership as abstract relation; unrestricted comprehension object R"],
   "conclusion": "No R with ∀x, x∈R ↔ x∉x; unrestricted comprehension inconsistent.",
   "notes": "That type theory is the right response is read, not proved.",
   "theorems": ["Noesis.Cores.russell_no_universal_comprehension"]},
 ],
 "alfred-tarski": [
  {"match": "indefinability of truth",
   "title": "indefinability of truth",
   "sourceText": "Pojęcie prawdy w językach nauk dedukcyjnych (The Concept of Truth in Formalized Languages)",
   "status": "proved",
   "premises": ["T-schema instance for liar sentence", "liar sentence L ↔ ¬True(L) (construction pending)"],
   "conclusion": "No truth predicate satisfying T-schema for a language containing its liar sentence (diagonal core).",
   "notes": "Arithmetised construction of L pending; derivation proved.",
   "theorems": ["Noesis.Cores.tarski_liar_core"]},
 ],
 "alan-turing": [
  {"match": "halting problem", "title": "halting problem",
   "sourceText": "On Computable Numbers, with an Application to the Entscheidungsproblem",
   "status": "proved",
   "premises": ["correct decider H (for contradiction)", "INTERPRETATION premise: program d opposing H on itself (machine construction pending)"],
   "conclusion": "Diagonal: no enumeration of Nat→Bool functions; halting decider + opposite program contradictory.",
   "notes": "Turing-machine construction discharging the premise is pending, labelled.",
   "theorems": ["Noesis.Cores.diagonal_no_enumeration", "Noesis.Cores.halting_diagonal"]},
 ],
 "al-khwarizmi": [
  {"match": "al-jabr restoration rules", "title": "al-jabr restoration rules",
   "sourceText": "The Compendious Book on Calculation by Completion and Balancing",
   "status": "proved",
   "premises": ["INTERPRETATION: equations over integers; positive-quantity case analysis pending"],
   "conclusion": "Restoration and balancing preserve solutions; completing-the-square identity.",
   "notes": "Quadratic case taxonomy pending.",
   "theorems": ["Noesis.Cores.khwarizmi_restoration", "Noesis.Cores.khwarizmi_balancing",
     "Noesis.Cores.khwarizmi_completing_square"]},
 ],
 "rene-descartes": [
  {"match": "cogito and clear-and-distinct criterion",
   "title": "cogito and clear-and-distinct criterion",
   "sourceText": "Meditationes de prima philosophia (Meditations on First Philosophy)",
   "status": "proved",
   "premises": ["I think", "INTERPRETATION bridge: whatever thinks exists"],
   "conclusion": "I exist, conditional on bridge; countermodel without bridge.",
   "notes": "Clear-and-distinct criterion itself pending.",
   "theorems": ["Noesis.Cores.descartes_cogito", "Noesis.Cores.cogito_needs_bridge"]},
 ],
 "anselm-of-canterbury": [
  {"match": "ontological argument from that than which nothing greater can be conceived",
   "title": "ontological argument from that than which nothing greater can be conceived",
   "sourceText": "Proslogion", "status": "proved",
   "premises": ["in intellect", "conceivable reality-existing alike counterpart",
     "INTERPRETATION: reality-existence makes counterpart greater", "nothing greater conceivable"],
   "conclusion": "God exists in reality, conditional on premises; countermodel without greater-premise (Gaunilo point).",
   "notes": "Ch.3 necessary-existence reply pending.",
   "theorems": ["Noesis.Cores.anselm_ontological", "Noesis.Cores.anselm_needs_conceivable_greater"]},
 ],
 "epicurus": [
  {"match": "Death is nothing to us argument from sensation and non-existence",
   "title": "Death is nothing to us argument from sensation and non-existence",
   "sourceText": "Letter to Menoeceus", "status": "proved",
   "premises": ["INTERPRETATION: harm requires existing sensing subject", "in death no sensation"],
   "conclusion": "Death does not harm the subject, conditional on sensation premise; countermodel without it.",
   "notes": "Deprivation accounts press the premise; labelled.",
   "theorems": ["Noesis.Cores.epicurus_death_is_nothing", "Noesis.Cores.epicurus_needs_sensation_premise"]},
 ],
 # STATEMENT tier
 "kurt-godel": [
  {"match": "incompleteness theorems", "title": "incompleteness theorems",
   "sourceText": "Über formal unentscheidbare Sätze der Principia Mathematica und verwandter Systeme (On Formally Undecidable Propositions)",
   "status": "statement",
   "premises": ["abstract System/Sentence/Proves/Consistent/ExpressesArithmetic (see Statements.lean)"],
   "conclusion": "Consistent arithmetic-expressing system has undecidable sentence — stated, not proved.",
   "notes": "Near-vacuous at this abstraction, flagged in record; obligation is full arithmetisation + diagonal lemma.",
   "theorems": ["Noesis.Statements.godel_first_incompleteness (FormalStatement, obligation open)"]},
 ],
 "immanuel-kant": [
  {"match": "categorical imperative as universalisation test",
   "title": "categorical imperative as universalisation test",
   "sourceText": "Grundlegung zur Metaphysik der Sitten (Groundwork of the Metaphysics of Morals)",
   "status": "statement",
   "premises": ["permissible → can will as universal law", "contradiction in conception → cannot so will"],
   "conclusion": "Contradiction in conception → not permissible — stated, obligation open.",
   "notes": "Depth is interpretation of contradiction in conception; not promoted on derivation alone.",
   "theorems": ["Noesis.Statements.kant_universalisation (FormalStatement, obligation open)"]},
 ],
 "nagarjuna": [
  {"match": "catuskoti tetralemma", "title": "catuskoti tetralemma",
   "sourceText": "Mulamadhyamakakarika", "status": "statement",
   "premises": ["four corners as negations, stated"],
   "conclusion": "False records classical tension — not a claimed refutation.",
   "notes": "Prasanga use vs bare corners is pending interpretation.",
   "theorems": ["Noesis.Statements.nagarjuna_catuskoti (FormalStatement, obligation open)"]},
 ],
 "confucius-kongzi": [
  {"match": "rectification of names (zhengming) as name-role fit",
   "title": "rectification of names (zhengming) as name-role fit",
   "sourceText": "Lunyu (Analects)", "status": "statement",
   "premises": ["names unrectified → speech not in accord", "speech not in accord → affairs not accomplished"],
   "conclusion": "Names unrectified → affairs not accomplished — stated, obligation open.",
   "notes": "13.3 chain compressed; omitted links are the substance.",
   "theorems": ["Noesis.Statements.confucius_rectification (FormalStatement, obligation open)"]},
 ],
 "david-hume": [
  {"match": "is-ought gap", "title": "is-ought gap",
   "sourceText": "A Treatise of Human Nature", "status": "statement",
   "premises": ["abstract Descriptive/Normative/Entails (see Statements.lean)"],
   "conclusion": "No purely descriptive premises entail normative conclusion — stated, not proved.",
   "notes": "Near-vacuous at this abstraction, flagged; obligation is defining sorts/entailment.",
   "theorems": ["Noesis.Statements.hume_is_ought (FormalStatement, obligation open)"]},
 ],
 "thomas-aquinas": [
  {"match": "five ways for existence of God", "title": "five ways for existence of God",
   "sourceText": "Summa theologiae", "status": "statement",
   "premises": ["something is moved by another", "regress premise compressed (substance, unformalised)"],
   "conclusion": "A first mover exists — schematic statement, obligation open.",
   "notes": "Other four ways pending separate records.",
   "theorems": ["Noesis.Statements.aquinas_first_way_schema (FormalStatement, obligation open)"]},
 ],
 "john-stuart-mill": [
  {"match": "harm principle", "title": "harm principle",
   "sourceText": "On Liberty", "status": "statement",
   "premises": ["competent adult + power justified → harms others"],
   "conclusion": "Competent adult + no harm to others → power not justified — stated, obligation open.",
   "notes": "Competence/consent/harm-vs-offence qualifications pending.",
   "theorems": ["Noesis.Statements.mill_harm_principle (FormalStatement, obligation open)"]},
 ],
}

TYPE_LEAN = {"formal-system": ".formalSystem", "rule-system": ".ruleSystem",
             "argument": ".argument", "dialogue-argument": ".dialogueArgument"}
LOAD_LEAN = {"low": ".low", "medium": ".medium", "high": ".high"}
STATUS_LEAN = {"proved": ".proved", "statement": ".statement", "pending": ".pending"}

def pending_reason(row):
    base = (f"PENDING: accounting record from {SNAPSHOT} snapshot; not yet hand-read "
            f"against source text in a deepening batch ({row['formalisation_type']}/"
            f"{row['interpretation_load']} priority); premises/conclusion not yet "
            f"extracted — inventing them would be pseudo-formalisation.")
    if row["public_domain_translation"] == "no":
        base += (" No public-domain translation in dataset: inventory from lawful "
                 "metadata/scholarship only until a lawful edition route is found.")
    elif row["public_domain_translation"] == "partial":
        base += " Public-domain translation only partial in dataset: edition route to be pinned per text."
    return base

def inventory_note(status):
    return {
      "ARCHIVED_TEXT": "PENDING inventory: archived lawful text available; argument extraction awaits its batch (formal-system/rule-system/low-load/archived first).",
      "ARCHIVED_HTML": "PENDING inventory: archived lawful HTML available; argument extraction awaits its batch.",
      "ARCHIVED_PDF": "PENDING inventory: archived lawful PDF available; argument extraction awaits its batch.",
      "METADATA_ONLY_COPYRIGHT": "PENDING inventory: copyright/metadata-only row; inventoried from lawful metadata/scholarship only, no copied text.",
      "NO_LAWFUL_EDITION_FOUND": "PENDING inventory: no lawful edition found in snapshot; metadata/scholarship only until a lawful route exists.",
      "LOST_OR_FRAGMENTARY": "PENDING inventory: lost/fragmentary transmission; inventory from fragments/testimonia in scholarship, marked as such.",
      "WALL": "PENDING inventory: access wall in snapshot; lawful metadata only.",
    }.get(status, f"PENDING inventory: corpus status {status}; lawful metadata only until route pinned.")

def main():
    checked = "--checked" in sys.argv
    rows = list(csv.DictReader(MERGED.open(), delimiter=";"))
    corpus = list(csv.DictReader(CORPUS.open(), delimiter=";"))
    assert len(rows) == 634, len(rows)
    assert len(corpus) == 1334, len(corpus)
    for r in rows:
        r["_slug"] = slugify(r["name"])
    slugs = [r["_slug"] for r in rows]
    assert len(set(slugs)) == 634, [s for s, c in collections.Counter(slugs).items() if c > 1]
    pascals = [pascal(s) for s in slugs]
    assert len(set(pascals)) == 634
    assert set(OVERRIDES) <= set(slugs), set(OVERRIDES) - set(slugs)

    corpus_by_name = collections.defaultdict(list)
    for c in corpus:
        corpus_by_name[c["philosopher"]].append(c)

    outdir = BASE / "Noesis/Philosophers"
    outdir.mkdir(parents=True, exist_ok=True)

    per_phil, per_text = {}, {}
    proved_cores, statement_records = [], []
    arg_counts = collections.Counter()
    dataset_args = 0

    for r in rows:
        slug, pas = r["_slug"], pascal(r["_slug"])
        texts = corpus_by_name.get(r["name"], [])
        archived = sum(1 for t in texts if t["status"].startswith("ARCHIVED"))
        overrides = OVERRIDES.get(slug, [])
        # argument records
        dataset_titles = [a.strip() for a in r["formalisable_arguments"].split("|") if a.strip()]
        dataset_args += len(dataset_titles)
        arg_recs = []
        used = set()
        for title in dataset_titles:
            ov = next((o for o in overrides if o["match"] == title), None)
            if ov:
                used.add(id(ov))
                arg_recs.append(ov)
            else:
                arg_recs.append({"title": title, "sourceText": "", "status": "pending",
                                 "premises": [], "conclusion": "",
                                 "notes": pending_reason(r), "theorems": []})
        for ov in overrides:
            if ov["match"] is None:
                arg_recs.append(ov)
            elif id(ov) not in used:
                raise SystemExit(f"override match not found: {slug} / {ov['match']}")
        for a in arg_recs:
            arg_counts[a["status"]] += 1
            entry = {"philosopher": slug, "name": r["name"], "argument": a["title"],
                     "source_text": a["sourceText"], "premises": a["premises"],
                     "conclusion": a["conclusion"], "notes": a["notes"],
                     "theorems": a["theorems"]}
            if a["status"] == "proved":
                proved_cores.append(entry)
            elif a["status"] == "statement":
                statement_records.append(entry)
        counts = collections.Counter(a["status"] for a in arg_recs)
        best = "proved" if counts["proved"] else "statement" if counts["statement"] else "pending"
        per_phil[slug] = {"name": r["name"], "merged_number": int(r["merged_number"]),
            "module": f"Noesis/Philosophers/{pas}.lean",
            "formalisation_type": r["formalisation_type"],
            "interpretation_load": r["interpretation_load"],
            "best_status": best,
            "arguments": {"proved": counts["proved"], "statement": counts["statement"],
                          "pending": counts["pending"], "total": len(arg_recs)},
            "text_rows": len(texts), "archived_text_rows": archived}

        # text records + per-text map; inventory from overrides pinned to title
        text_recs = []
        for t in texts:
            inv = [a["title"] for a in arg_recs
                   if a["status"] != "pending" and a["sourceText"] == t["text_title"]]
            inv_status = "pending"
            if inv:
                sts = [a["status"] for a in arg_recs if a["title"] in inv]
                inv_status = "proved" if "proved" in sts else "statement"
            note = (f"Argument inventory hand-deepened: {len(inv)} argument(s) at "
                    f"{inv_status.upper()} tier; remaining arguments in this text PENDING extraction."
                    if inv else inventory_note(t["status"]))
            text_recs.append((t, inv, inv_status, note))
            key = f"{slug} | {t['text_title']} | {t['edition']}"
            per_text[key] = {"philosopher": slug, "title": t["text_title"],
                "edition": t["edition"], "corpus_status": t["status"],
                "inventory_status": inv_status,
                "arguments_identified": inv,
                "arguments": {"proved": sum(1 for a in arg_recs if a["title"] in inv and a["status"]=="proved"),
                              "statement": sum(1 for a in arg_recs if a["title"] in inv and a["status"]=="statement"),
                              "pending": 0},
                "note": note}
        assert len(per_text) <= 1334

        # ---- write Lean module ----
        L = ["import Noesis.Framework", ""]
        L.append(f"/-! Generated accounting module for {r['name']} (merged #{r['merged_number']}).")
        L.append(f"    Snapshot {SNAPSHOT}. Generated by scripts/generate_modules.py;")
        L.append("    hand-deepening happens in Noesis/Cores/, Noesis/Statements.lean,")
        L.append("    Noesis/Crito.lean, Noesis/Apology.lean plus OVERRIDES in the generator.")
        L.append("    PENDING is the honest default; see Framework.lean status discipline. -/")
        L.append("")
        L.append(f"namespace Noesis.Philosophers.{pas}")
        L.append("")
        L.append("open Noesis")
        L.append("")
        L.append("def record : PhilosopherRecord where")
        L.append(f"  slug := {lean_str(slug)}")
        L.append(f"  mergedNumber := {int(r['merged_number'])}")
        L.append(f"  name := {lean_str(r['name'])}")
        L.append(f"  dates := {lean_str(r['dates'])}")
        L.append(f"  region := {lean_str(r['region'])}")
        L.append(f"  traditionOrSchool := {lean_str(r['tradition_or_school'])}")
        key_texts = [k.strip() for k in r["key_texts"].split("|") if k.strip()]
        L.append(f"  keyTexts := {lean_list_str(key_texts)}")
        L.append(f"  formalisationType := {TYPE_LEAN[r['formalisation_type']]}")
        L.append(f"  interpretationLoad := {LOAD_LEAN[r['interpretation_load']]}")
        L.append(f"  sourceLanguage := {lean_str(r['source_language'])}")
        L.append(f"  publicDomainTranslation := {lean_str(r['public_domain_translation'])}")
        L.append(f"  corpusTextRows := {len(texts)}")
        L.append(f"  archivedTextRows := {archived}")
        L.append("")
        L.append(f"/-- All {len(texts)} corpus text row(s) for this philosopher. -/")
        L.append("def texts : List TextRecord := [")
        for t, inv, inv_status, note in text_recs:
            L.append("  { philosopherSlug := " + lean_str(slug) + ",")
            L.append(f"    title := {lean_str(t['text_title'])},")
            L.append(f"    edition := {lean_str(t['edition'])},")
            L.append(f"    translator := {lean_str(t['translator'])},")
            L.append(f"    language := {lean_str(t['language'])},")
            L.append(f"    corpusStatus := {lean_str(t['status'])},")
            L.append(f"    licenceBasis := {lean_str(t['licence_basis'])},")
            L.append(f"    localPath := {lean_str(t['local_path'])},")
            L.append(f"    argumentInventory := {lean_list_str(inv)},")
            L.append(f"    inventoryStatus := {STATUS_LEAN[inv_status]},")
            L.append(f"    inventoryNote := {lean_str(note)} }},")
        L.append("]")
        L.append("")
        L.append(f"/-- All {len(arg_recs)} argument record(s): dataset arguments plus hand-deepened extras. -/")
        L.append("def arguments : List ArgumentRecord := [")
        for a in arg_recs:
            obligation = ("; ".join(a["theorems"]) if a["status"] != "pending"
                          else a["notes"])
            L.append("  { title := " + lean_str(a["title"]) + ",")
            L.append(f"    philosopherSlug := {lean_str(slug)},")
            L.append(f"    sourceText := {lean_str(a['sourceText'])},")
            L.append(f"    premises := {lean_list_str(a['premises'])},")
            L.append(f"    conclusion := {lean_str(a['conclusion'])},")
            L.append(f"    interpretationNotes := {lean_str(a['notes'])},")
            L.append(f"    status := {STATUS_LEAN[a['status']]},")
            L.append(f"    proofObligationOrReason := {lean_str(obligation)} }},")
        L.append("]")
        L.append("")
        L.append(f"end Noesis.Philosophers.{pas}")
        L.append("")
        (outdir / f"{pas}.lean").write_text("\n".join(L))

    # AllPhilosophers import index
    idx = []
    idx += [f"import Noesis.Philosophers.{pascal(r['_slug'])}" for r in rows]
    idx.append("")
    (BASE / "Noesis/AllPhilosophers.lean").write_text("\n".join(idx))

    # batch order (partition of all 634)
    def batch_of(r):
        t, load = r["formalisation_type"], r["interpretation_load"]
        if t == "formal-system" and load == "low": return 1
        if t == "formal-system": return 2
        if t == "rule-system" and load == "low": return 3
        if t == "rule-system": return 4
        if load == "low": return 5
        if t == "dialogue-argument": return 6
        if load == "medium": return 7
        return 8
    batches = []
    labels = {1: "formal-system, low interpretation load",
              2: "formal-system, medium/high load",
              3: "rule-system, low load",
              4: "rule-system, medium/high load",
              5: "remaining low-load (argument/dialogue)",
              6: "dialogue-argument, medium/high load",
              7: "argument, medium load",
              8: "argument, high load"}
    for b in range(1, 9):
        members = [r for r in rows if batch_of(r) == b]
        members.sort(key=lambda r: int(r["merged_number"]))
        batches.append({"batch": b, "criterion": labels[b], "count": len(members),
                        "slugs": [r["_slug"] for r in members]})
    assert sum(b["count"] for b in batches) == 634

    total_args = sum(arg_counts.values())
    status = {
      "snapshot_date": SNAPSHOT,
      "last_checked_date": SNAPSHOT if checked else None,
      "toolchain": "installed",
      "toolchain_detail": "Lean 4.36.0 via elan 4.5.0; lean-toolchain pinned leanprover/lean4:v4.36.0; no Mathlib, no external dependencies",
      "checked": checked,
      "check_command": "export PATH=\"$HOME/.elan/bin:$PATH\" && cd ~/workspace/noesis/formalisation && lake build",
      "counts": {
        "philosophers": 634,
        "modules_generated": 634,
        "text_rows": 1334,
        "text_rows_with_record": len(per_text),
        "dataset_arguments": dataset_args,
        "extra_hand_deepened_arguments": total_args - dataset_args,
        "arguments_identified": total_args,
        "arguments": {"proved": arg_counts["proved"], "statement": arg_counts["statement"],
                      "pending": arg_counts["pending"], "total": total_args},
        "philosophers_by_best_status": dict(collections.Counter(
            v["best_status"] for v in per_phil.values())),
        "text_rows_by_corpus_status": dict(collections.Counter(
            t["status"] for t in corpus)),
        "text_rows_by_inventory_status": dict(collections.Counter(
            v["inventory_status"] for v in per_text.values())),
      },
      "proved_cores": proved_cores,
      "statement_records": statement_records,
      "extra_texts_not_in_corpus_index": [
        {"philosopher": "plato", "title": "Crito",
         "edition": "Jowett translation, Project Gutenberg #1657",
         "note": "Hand-deepened Socrates core; not one of the 1,334 corpus rows (Plato rows are Republic/Phaedo/Theaetetus)."},
        {"philosopher": "plato", "title": "Apology",
         "edition": "Jowett translation, Project Gutenberg #1656",
         "note": "Hand-deepened Socrates core; not one of the 1,334 corpus rows."}],
      "interpretation_choices": [
        "PROVED = kernel-checked derivation from explicit premises; contested premises are hypotheses flagged INTERPRETATION, never axioms.",
        "STATEMENT = premises+conclusion as Lean propositions, proof obligation open and labelled; not counted as proved.",
        "PENDING = structured record only, reason stated; premises never invented for generated records.",
        "Aristotle A/E/I/O in modern predicate logic; existential import explicit (Darapti countermodel).",
        "Stoic conditional as material implication (contested; flagged).",
        "Boole classes as extensional predicates; non-Boolean expressions pending.",
        "Turing/Tarski: diagonal derivation proved, machine/arithmetisation construction pending and labelled.",
        "Crito agreement-binds-despite-injustice and Apology recognised-ignorance bridge are explicit load-bearing premises with countermodels.",
      ],
      "batch_order": batches,
      "per_philosopher": per_phil,
      "per_text": per_text,
    }
    (BASE / "status.json").write_text(json.dumps(status, indent=1, ensure_ascii=False) + "\n")
    print(json.dumps(status["counts"], indent=1))
    print("proved cores:", len(proved_cores), "statement:", len(statement_records))

if __name__ == "__main__":
    main()
