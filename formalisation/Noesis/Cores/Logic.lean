/-!
# Formal-system cores: Chrysippus, Boole, Frege, Russell,
# Tarski, Turing, al-Khwarizmi

Each section is one dataset argument, hand-deepened.
Premises are explicit hypotheses; INTERPRETATION flags mark
where the modern rendering adds structure the text does not
state in this form. Countermodels mark where a tempting
stronger claim fails.
-/

namespace Noesis.Cores

/-! ## Chrysippus — Stoic propositional logic, indemonstrables

Dataset argument: "Stoic propositional logic with
indemonstrable argument forms" (formal-system, high
interpretation load, fragmentary transmission — the forms
survive through later reports, e.g. Diogenes Laertius and
Sextus Empiricus, not Chrysippus' own text).

INTERPRETATION: the Stoic conditional ("if p then q") is
rendered as material implication and disjunction as
exclusive-or in the third form where the reports require
it; both renderings are contested in the scholarship
(Philonian vs. Diodorean conditionals). What is proved is
that the five indemonstrable forms are valid *under this
rendering*, and that affirming the consequent — not among
them — is invalid, by countermodel. The historical claim
that these were Chrysippus' forms is read, not proved. -/

section Chrysippus
variable {p q : Prop}

/-- First indemonstrable (modus ponens). -/
theorem chrysippus_first (h : p → q) (hp : p) : q := h hp

/-- Second indemonstrable (modus tollens). -/
theorem chrysippus_second (h : p → q) (hq : ¬ q) : ¬ p :=
  fun hp => hq (h hp)

/-- Third indemonstrable: not both p and q; p; therefore
    not q. (Negated conjunction form.) -/
theorem chrysippus_third (h : ¬ (p ∧ q)) (hp : p) : ¬ q :=
  fun hq => h ⟨hp, hq⟩

/-- Fourth indemonstrable: p or q (exclusive); p; therefore
    not q. Exclusive disjunction is stated as the pair
    (p ∨ q) ∧ ¬ (p ∧ q) to keep the interpretation visible. -/
theorem chrysippus_fourth
    (h : (p ∨ q) ∧ ¬ (p ∧ q)) (hp : p) : ¬ q :=
  fun hq => h.2 ⟨hp, hq⟩

/-- Fifth indemonstrable: p or q; not p; therefore q.
    Valid for inclusive disjunction already. -/
theorem chrysippus_fifth (h : p ∨ q) (hp : ¬ p) : q := by
  cases h with
  | inl h => exact absurd h hp
  | inr h => exact h

end Chrysippus

/-- **Countermodel.** Affirming the consequent is not valid:
    p → q and q can both hold with p false. The Stoic list
    excludes it; the formalisation proves the exclusion is
    correct under the material rendering. -/
theorem affirming_consequent_invalid :
    ∃ p q : Prop, (p → q) ∧ q ∧ ¬ p :=
  ⟨False, True, fun h => False.elim h, trivial, fun h => h⟩

/-! ## George Boole — Boolean algebra of classes

Dataset argument: "Boolean algebra of classes and
propositions" (formal-system, low load). INTERPRETATION:
classes are predicates over a domain, complement and union
are pointwise, and class equality is extensional
(pointwise iff). Boole's own algebra also allowed
expressions modern Boolean algebra rejects (e.g. x + y
for overlapping classes); that part is pending, not
silently modernised. Proved: De Morgan and distributivity
for classes under the extensional reading. -/

section Boole
variable {α : Type} {A B C : α → Prop}

/-- De Morgan for classes: complement of union is
    intersection of complements, pointwise. -/
theorem boole_de_morgan_union :
    ∀ x, (¬ (A x ∨ B x)) ↔ (¬ A x ∧ ¬ B x) := by
  intro x
  constructor
  · intro h
    exact ⟨fun ha => h (Or.inl ha), fun hb => h (Or.inr hb)⟩
  · intro h hab
    cases hab with
    | inl ha => exact h.1 ha
    | inr hb => exact h.2 hb

/-- Distributivity of intersection over union for classes. -/
theorem boole_distributivity :
    ∀ x, (A x ∧ (B x ∨ C x)) ↔ ((A x ∧ B x) ∨ (A x ∧ C x)) := by
  intro x
  constructor
  · intro h
    cases h.2 with
    | inl hb => exact Or.inl ⟨h.1, hb⟩
    | inr hc => exact Or.inr ⟨h.1, hc⟩
  · intro h
    cases h with
    | inl h => exact ⟨h.1, Or.inl h.2⟩
    | inr h => exact ⟨h.1, Or.inr h.2⟩

/-- Complement is involutive classically — and the proof
    honestly needs classical logic (`Classical.byContradiction`
    via `by_contra`-style reasoning is *not* used; instead
    decidability is taken as an explicit premise, since
    Boole's classes are determinate). With the premise,
    ¬¬A = A pointwise. -/
theorem boole_complement_involutive
    (decidable : ∀ x, A x ∨ ¬ A x) :
    ∀ x, (¬ ¬ A x) ↔ A x := by
  intro x
  constructor
  · intro h
    cases decidable x with
    | inl ha => exact ha
    | inr ha => exact absurd ha h
  · intro ha hna
    exact hna ha

end Boole

/-! ## Gottlob Frege — predicate logic with quantifiers

Dataset argument: "predicate logic with quantifiers"
(formal-system). The formalisation proves the exact point
where quantifier inference needs a non-empty domain —
Frege's logic assumes one — by proving the inference with
the premise and refuting it without (empty-domain
countermodel, using `Empty`). -/

section Frege
variable {α : Type} {P : α → Prop}

/-- Universal instantiation to existence, *with* the
    non-empty-domain premise explicit. -/
theorem frege_forall_to_exists_with_nonempty
    (h : ∀ x, P x) (nonempty : ∃ _x : α, True) :
    ∃ x, P x := by
  obtain ⟨x, _⟩ := nonempty
  exact ⟨x, h x⟩

end Frege

/-- **Countermodel.** Without non-emptiness, ∀x P x does not
    yield ∃x P x: over the empty domain the universal holds
    vacuously and the existential fails. -/
theorem frege_forall_to_exists_fails_empty :
    (∀ _x : Empty, False) ∧ ¬ ∃ _x : Empty, False :=
  ⟨fun x => Empty.elim x, fun ⟨x, _⟩ => Empty.elim x⟩

/-! ## Bertrand Russell — the paradox behind theory of types

Dataset arguments include "theory of types". The paradox
that motivated it is formalised here as an extra argument
record (it is not a separate dataset row): unrestricted
comprehension over a membership relation is inconsistent.
INTERPRETATION: membership is an abstract relation
`mem : α → α → Prop`; no set theory is assumed. What is
proved is the diagonal inconsistency itself; that type
theory is the right response is read, not proved. -/

/-- **Theorem (Russell diagonal).** There is no object `R`
    such that for all `x`, `x ∈ R ↔ x ∉ x`. -/
theorem russell_no_universal_comprehension
    {α : Type} (mem : α → α → Prop) :
    ¬ ∃ R : α, ∀ x, mem x R ↔ ¬ mem x x := by
  rintro ⟨R, hR⟩
  have h := hR R
  by_cases hRR : mem R R
  · exact h.mp hRR hRR
  · exact hRR (h.mpr hRR)

/-! ## Alfred Tarski — indefinability of truth, liar core

Dataset argument: "indefinability of truth" (formal-system,
low load). Full Tarski undefinability needs arithmetisation;
what is proved here is its diagonal core: a truth predicate
satisfying the T-schema for a liar sentence is inconsistent.
INTERPRETATION: sentences are abstract, `TruePred` is a
predicate on sentence-codes, and the liar sentence `L`
satisfies `L ↔ ¬ TruePred L` as an explicit premise (its
construction via diagonalisation is the pending part).
The derivation from T-schema + liar to contradiction is
proved; the construction of `L` in arithmetic is not
claimed. -/

/-- **Theorem (Tarski liar core).** If a truth predicate
    satisfies the T-schema instance for a sentence `L`
    (`TruePred L ↔ L`) and `L` is a liar sentence
    (`L ↔ ¬ TruePred L`), contradiction follows. Hence no
    such truth predicate exists for a language containing
    its own liar sentence. -/
theorem tarski_liar_core
    {Sentence : Type} (TruePred : Sentence → Prop)
    (L : Sentence) (Lprop : Prop)
    (tSchema : TruePred L ↔ Lprop)
    (liar : Lprop ↔ ¬ TruePred L) :
    False := by
  by_cases h : TruePred L
  · exact liar.mp (tSchema.mp h) h
  · exact h (tSchema.mpr (liar.mpr h))

/-! ## Alan Turing — halting problem, diagonal core

Dataset argument: "halting problem" (formal-system, low
load). Two proved pieces: (1) the pure diagonal fact that
no enumeration exhausts all Bool-valued functions on Nat
(Cantor diagonal, the engine of Turing's proof);
(2) the halting contradiction *given* the construction
premise that a program exists whose halting behaviour
opposes the decider's prediction on itself.
INTERPRETATION: programs, halting and the decider are
abstract; Turing's machine construction that discharges
the premise in (2) is the pending, text-specific part and
is labelled as such. Nothing here claims a formalisation
of Turing machines themselves. -/

/-- **Theorem (diagonal).** No function `f : Nat → Nat → Bool`
    enumerates all Bool-valued functions: the diagonal
    `fun n => !(f n n)` differs from every row. -/
theorem diagonal_no_enumeration
    (f : Nat → Nat → Bool) :
    ∃ g : Nat → Bool, ∀ n, g ≠ f n := by
  refine ⟨fun n => !(f n n), fun n h => ?_⟩
  have hn : (!(f n n)) = f n n := by
    have := congrFun h n
    simp at this
  cases hfn : f n n <;> simp [hfn] at hn

/-- **Theorem (halting, conditional diagonal).** Given a
    decider `H` that correctly predicts halting
    (`H n = true ↔ Halts n n` for self-application) and a
    program `d` constructed to do the opposite of the
    prediction on itself (`Halts d d ↔ H d = false`),
    contradiction. The construction of `d` from `H` is
    Turing's machine argument; here it is an explicit
    premise, so the theorem proves the diagonal step and
    honestly labels the construction step as read/pending. -/
theorem halting_diagonal
    (Halts : Nat → Nat → Prop) (H : Nat → Bool)
    (Hcorrect : ∀ n, (H n = true) ↔ Halts n n)
    (d : Nat) (dOpposite : Halts d d ↔ H d = false) :
    False := by
  cases hHd : H d with
  | true =>
      have hHalts : Halts d d := (Hcorrect d).mp hHd
      have : H d = false := dOpposite.mp hHalts
      rw [hHd] at this
      exact Bool.noConfusion this
  | false =>
      have hHalts : Halts d d := dOpposite.mpr hHd
      have : H d = true := (Hcorrect d).mpr hHalts
      rw [hHd] at this
      exact Bool.noConfusion this

/-! ## al-Khwarizmi — al-jabr restoration rules

Dataset argument: "al-jabr restoration rules"
(formal-system, low load). INTERPRETATION: equations over
the integers; al-Khwarizmi's quantities are positive and
his case analysis (squares, roots, numbers) is richer than
one restoration rule. Proved: restoration (moving a
subtracted term across the equation) and balancing preserve
solutions, and the completing-the-square identity in the
form his quadratic procedure uses. Arithmetic is checked
by `omega`/`grind` (core Lean tactics); axiom audit below
shows exactly what those tactics depend on. -/

/-- Restoration (al-jabr): from `x + b = c`, restore to
    `x = c - b`; solutions are preserved both ways. -/
theorem khwarizmi_restoration (x b c : Int) :
    (x + b = c) ↔ (x = c - b) := by omega

/-- Balancing (al-muqabala): cancelling a common term from
    both sides preserves the equation. -/
theorem khwarizmi_balancing (x y b : Int) :
    (x + b = y + b) ↔ (x = y) := by omega

/-- Completing the square, identity form: `(x + b)²` expands
    to `x² + 2bx + b²`, the step that turns a quadratic
    procedure into a square-root extraction. -/
theorem khwarizmi_completing_square (x b : Int) :
    (x + b) * (x + b) = x * x + 2 * x * b + b * b := by grind

end Noesis.Cores

#print axioms Noesis.Cores.chrysippus_second
#print axioms Noesis.Cores.chrysippus_fifth
#print axioms Noesis.Cores.affirming_consequent_invalid
#print axioms Noesis.Cores.boole_de_morgan_union
#print axioms Noesis.Cores.boole_distributivity
#print axioms Noesis.Cores.frege_forall_to_exists_fails_empty
#print axioms Noesis.Cores.russell_no_universal_comprehension
#print axioms Noesis.Cores.tarski_liar_core
#print axioms Noesis.Cores.diagonal_no_enumeration
#print axioms Noesis.Cores.halting_diagonal
#print axioms Noesis.Cores.khwarizmi_restoration
#print axioms Noesis.Cores.khwarizmi_completing_square
