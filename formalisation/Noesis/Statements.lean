import Noesis.Framework

/-!
# STATEMENT-tier formalisations (proof obligations open)

Premises and conclusion are formalised as Lean propositions
in `FormalStatement` records. **Nothing in this file is
claimed proved.** Each record's `ProofObligation`
(see Framework) is open and labelled; moving any of these
to PROVED requires a checked theorem, in a later batch,
with interpretation choices re-examined against the source
text. These are hand-deepened statements, chosen across
formal-system / rule-system / argument types to show the
tier honestly — including cases (Gödel) where the full
proof is a major formalisation project, not a batch item.
-/


namespace Noesis.Statements

open Noesis

/-- Gödel, first incompleteness theorem — STATEMENT.
    Dataset argument: "incompleteness theorems"
    (formal-system). INTERPRETATION: `System`, `Sentence`,
    `Proves`, `Consistent`, `ExpressesArithmetic` are
    abstract; the real theorem needs a recursively
    axiomatisable system interpreting Robinson arithmetic,
    Gödel numbering and the diagonal lemma. Stating it at
    this abstraction is honest only as a statement record:
    the proof obligation is the entire arithmetisation,
    and no part of it is claimed here. -/
def godel_first_incompleteness
    {System Sentence : Type}
    (Proves : System → Sentence → Prop)
    (Consistent ExpressesArithmetic : System → Prop)
    (Neg : Sentence → Sentence) :
    FormalStatement where
  title := "incompleteness theorems"
  philosopherSlug := "kurt-godel"
  sourceText :=
    "Über formal unentscheidbare Sätze der Principia Mathematica und verwandter Systeme (On Formally Undecidable Propositions)"
  premises :=
    [ ∀ T : System, Consistent T → ExpressesArithmetic T →
        ∃ G : Sentence, ¬ Proves T G ∧ ¬ Proves T (Neg G) ]
  conclusion :=
    ∀ T : System, Consistent T → ExpressesArithmetic T →
      ∃ G : Sentence, ¬ Proves T G ∧ ¬ Proves T (Neg G)
  interpretationNotes :=
    "STATEMENT only, and deliberately near-vacuous at this abstraction: premise and conclusion coincide because the content is in the undefined predicates. Recorded to mark the obligation honestly — a genuine formalisation must define provability for a concrete arithmetic system and prove the diagonal lemma. Not counted as depth."

-- NOTE on the Gödel record above: its premise/conclusion
-- coincidence is flagged in its own notes. It exists so the
-- accounting shows STATEMENT-with-obligation rather than
-- silently omitting the hardest formal-system case. The
-- records below have genuine premise/conclusion structure.

/-- Kant, categorical imperative as universalisation test —
    STATEMENT. Dataset argument: "categorical imperative as
    universalisation test" (argument, high load).
    INTERPRETATION: maxims, universal law and contradiction
    in conception/will are abstract predicates; Kant's
    distinction between the two contradiction types and
    the humanity formula are not modelled. Proof obligation:
    derive permissibility conditions from universalisation
    once `ContradictionInConception` is given content
    faithful to Groundwork ch. 2 — an interpretation task
    before it is a proof task. -/
def kant_universalisation
    {Maxim Agent : Type}
    (CanWillAsUniversalLaw : Agent → Maxim → Prop)
    (ContradictionInConception : Maxim → Prop)
    (Permissible : Agent → Maxim → Prop) :
    FormalStatement where
  title := "categorical imperative as universalisation test"
  philosopherSlug := "immanuel-kant"
  sourceText := "Grundlegung zur Metaphysik der Sitten (Groundwork of the Metaphysics of Morals)"
  premises :=
    [ ∀ (a : Agent) (m : Maxim),
        Permissible a m → CanWillAsUniversalLaw a m,
      ∀ m : Maxim,
        ContradictionInConception m →
          ∀ a : Agent, ¬ CanWillAsUniversalLaw a m ]
  conclusion :=
    ∀ (a : Agent) (m : Maxim),
      ContradictionInConception m → ¬ Permissible a m
  interpretationNotes :=
    "STATEMENT: premises formalised; obligation open pending a faithful account of contradiction in conception (false promising is the test case). The derivation, once premises are granted, is short — the depth is in the interpretation, so it is not promoted to PROVED on the strength of the derivation alone."

/-- Nagarjuna, catuṣkoṭi tetralemma — STATEMENT.
    Dataset argument: "catuskoti tetralemma" (argument,
    high load). INTERPRETATION: the four corners (is, is
    not, both, neither) are stated for an abstract
    proposition `p` about a phenomenon's intrinsic
    existence; Madhyamaka readings dispute whether the
    tetralemma is a logical form, a therapeutic device, or
    both, and Sanskrit/Tibetan transmission matters.
    Obligation: none claimed until a reading is chosen and
    defended against the Mūlamadhyamakakārikā text. -/
def nagarjuna_catuskoti (p : Prop) : FormalStatement where
  title := "catuskoti tetralemma"
  philosopherSlug := "nagarjuna"
  sourceText := "Mulamadhyamakakarika"
  premises :=
    [ ¬ p,
      ¬ ¬ p,
      ¬ (p ∧ ¬ p),
      ¬ ¬ (p ∨ ¬ p) ]
  conclusion := False
  interpretationNotes :=
    "STATEMENT: the four negations as premises are jointly inconsistent in classical logic, which is precisely why the reading matters — Nagarjuna is not straightforwardly asserting all four as classical premises. Formalising the prasanga use, rather than the bare corners, is the pending interpretation work. Conclusion False records the tension, not a claimed refutation of Nagarjuna."

/-- Confucius, rectification of names — STATEMENT.
    Dataset argument: "rectification of names (zhengming) as
    name-role fit" (dialogue-argument, medium load).
    Source: Analects 13.3. INTERPRETATION: name-role fit,
    speech accord and affairs accomplished are abstract
    predicates over roles; the chain in 13.3 (names not
    rectified → speech not in accord → affairs not
    accomplished → rites/music and punishments fail) is
    stated as conditional premises. Obligation: textual
    work on each link before any derivation counts. -/
def confucius_rectification
    {Role : Type}
    (NamesRectified SpeechInAccord AffairsAccomplished :
      Role → Prop) :
    FormalStatement where
  title := "rectification of names (zhengming) as name-role fit"
  philosopherSlug := "confucius-kongzi"
  sourceText := "Lunyu (Analects)"
  premises :=
    [ ∀ r : Role, ¬ NamesRectified r → ¬ SpeechInAccord r,
      ∀ r : Role, ¬ SpeechInAccord r → ¬ AffairsAccomplished r ]
  conclusion :=
    ∀ r : Role, ¬ NamesRectified r → ¬ AffairsAccomplished r
  interpretationNotes :=
    "STATEMENT: the 13.3 chain compressed to two links; rites, music, punishments and the people's ease are omitted links, to be restored in hand-deepening. Derivation would be transitivity; not promoted to PROVED because the omitted links are the substance."

/-- Hume, is-ought gap — STATEMENT. Dataset argument:
    "is-ought gap" (argument, medium load). Source:
    Treatise 3.1.1. INTERPRETATION: descriptive and
    normative propositions are abstract sorts with an
    entailment relation; Hume's observation is stated as
    the claim that no purely descriptive premise set
    entails a normative conclusion. Obligation: this needs
    a logic of entailment and a defence of the
    descriptive/normative sort distinction — both contested
    (e.g. institutional facts) — before proof is meaningful. -/
def hume_is_ought
    {Prop' : Type}
    (Descriptive Normative : Prop' → Prop)
    (Entails : List Prop' → Prop' → Prop) :
    FormalStatement where
  title := "is-ought gap"
  philosopherSlug := "david-hume"
  sourceText := "A Treatise of Human Nature"
  premises :=
    [ ∀ (ps : List Prop') (q : Prop'),
        (∀ p ∈ ps, Descriptive p) → Normative q →
          ¬ Entails ps q ]
  conclusion :=
    ∀ (ps : List Prop') (q : Prop'),
      (∀ p ∈ ps, Descriptive p) → Normative q →
        ¬ Entails ps q
  interpretationNotes :=
    "STATEMENT, near-vacuous at this abstraction like the Gödel record: the content is in the undefined Descriptive/Normative/Entails. Recorded so the obligation — define the sorts and entailment, then prove or refute — is visible in accounting rather than omitted."

/-- Aquinas, five ways as a schema — STATEMENT.
    Dataset argument: "five ways for existence of God"
    (argument, medium load). Source: Summa theologiae
    I, q.2, a.3. INTERPRETATION: one schematic way
    (motion/change) is stated with abstract predicates;
    the other four ways and the act/potency analysis are
    pending separate records. Obligation: each way needs
    its own premises (regress, essentially ordered series)
    hand-read before derivation. -/
def aquinas_first_way_schema
    {Being : Type}
    (MovedBy : Being → Being → Prop)
    (FirstMover : Being → Prop) :
    FormalStatement where
  title := "five ways for existence of God"
  philosopherSlug := "thomas-aquinas"
  sourceText := "Summa theologiae"
  premises :=
    [ ∃ b : Being, ∃ c : Being, MovedBy b c,
      ∀ b : Being, (∃ c : Being, MovedBy b c) →
        ∃ f : Being, FirstMover f ]
  conclusion := ∃ f : Being, FirstMover f
  interpretationNotes :=
    "STATEMENT: schematic first way only; the second premise compresses the regress argument, which is the substance and is not yet formalised. Not promoted to PROVED: deriving the conclusion from the compressed premise would be pseudo-depth."

/-- Mill, harm principle — STATEMENT (rule-system use).
    Dataset argument: "harm principle" (argument, low
    load). Source: On Liberty ch. 1. INTERPRETATION:
    power over a competent adult, harm to others, and
    justification are abstract predicates; Mill's
    competence and self-regarding qualifications are
    explicit premises-to-be. Obligation: state the
    qualifications faithfully, then the conditional
    derivation is short; depth is interpretive. -/
def mill_harm_principle
    {Agent Action : Type}
    (HarmsOthers : Agent → Action → Prop)
    (PowerJustified : Agent → Action → Prop)
    (CompetentAdult : Agent → Prop) :
    FormalStatement where
  title := "harm principle"
  philosopherSlug := "john-stuart-mill"
  sourceText := "On Liberty"
  premises :=
    [ ∀ (a : Agent) (x : Action),
        CompetentAdult a → PowerJustified a x →
          HarmsOthers a x ]
  conclusion :=
    ∀ (a : Agent) (x : Action),
      CompetentAdult a → ¬ HarmsOthers a x →
        ¬ PowerJustified a x
  interpretationNotes :=
    "STATEMENT: contrapositive form stated as conclusion; obligation open pending faithful treatment of competence, consent and harm vs. offence in On Liberty. Not promoted to PROVED on contraposition alone."

end Noesis.Statements
