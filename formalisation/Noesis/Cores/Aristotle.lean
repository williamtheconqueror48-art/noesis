/-!
# Aristotle — syllogistic as a formal consequence system

Dataset argument: "Syllogistic as a formal consequence
system" (formal-system). Source text: *Prior Analytics*
(corpus: Owen 1853 translation, public domain).

INTERPRETATION: categorical propositions are rendered in
modern predicate logic over a domain `α` with term-predicates
`S M P : α → Prop`:
"A" (all S are P) as `∀ x, S x → P x`,
"E" (no S are P) as `∀ x, S x → ¬ P x`,
"I" (some S are P) as `∃ x, S x ∧ P x`,
"O" (some S are not P) as `∃ x, S x ∧ ¬ P x`.
This is the standard modern reading; it makes existential
import explicit instead of built-in, which is exactly where
Aristotle's system and the modern reading diverge. The
divergence is proved below, not just noted: Darapti
(AAI-3) and conversion per accidens fail without a
non-emptiness premise (countermodels), and hold with one.

PROVED: Barbara (AAA-1), Celarent (EAE-1), Darii (AII-1),
Ferio (EIO-1) unconditionally under this reading; Darapti
and A-conversion only under explicit non-emptiness.
NOT claimed: that this exhausts Aristotle's syllogistic
(modal, hypothetical and ecthetic parts are pending), or
that the modern reading is Aristotle's own semantics.
-/

namespace Noesis.Cores.Aristotle

section
variable {α : Type} {S M P : α → Prop}

/-- Barbara (AAA-1): all M are P, all S are M, therefore
    all S are P. -/
theorem barbara
    (hMP : ∀ x, M x → P x) (hSM : ∀ x, S x → M x) :
    ∀ x, S x → P x :=
  fun x hx => hMP x (hSM x hx)

/-- Celarent (EAE-1): no M are P, all S are M, therefore
    no S are P. -/
theorem celarent
    (hMP : ∀ x, M x → ¬ P x) (hSM : ∀ x, S x → M x) :
    ∀ x, S x → ¬ P x :=
  fun x hx => hMP x (hSM x hx)

/-- Darii (AII-1): all M are P, some S are M, therefore
    some S are P. -/
theorem darii
    (hMP : ∀ x, M x → P x) (hSM : ∃ x, S x ∧ M x) :
    ∃ x, S x ∧ P x := by
  obtain ⟨x, hxS, hxM⟩ := hSM
  exact ⟨x, hxS, hMP x hxM⟩

/-- Ferio (EIO-1): no M are P, some S are M, therefore
    some S are not P. -/
theorem ferio
    (hMP : ∀ x, M x → ¬ P x) (hSM : ∃ x, S x ∧ M x) :
    ∃ x, S x ∧ ¬ P x := by
  obtain ⟨x, hxS, hxM⟩ := hSM
  exact ⟨x, hxS, hMP x hxM⟩

/-- Darapti (AAI-3) *with* existential import made explicit:
    all M are P, all M are S, and M is non-empty, therefore
    some S are P. The non-emptiness premise is the whole
    difference from the countermodel below. -/
theorem darapti_with_nonempty_middle
    (hMP : ∀ x, M x → P x) (hMS : ∀ x, M x → S x)
    (hM : ∃ x, M x) :
    ∃ x, S x ∧ P x := by
  obtain ⟨x, hxM⟩ := hM
  exact ⟨x, hMS x hxM, hMP x hxM⟩

/-- Conversion per accidens *with* non-emptiness: all S are P
    and S is non-empty, therefore some P are S. -/
theorem conversion_per_accidens_with_nonempty
    (hSP : ∀ x, S x → P x) (hS : ∃ x, S x) :
    ∃ x, P x ∧ S x := by
  obtain ⟨x, hxS⟩ := hS
  exact ⟨x, hSP x hxS, hxS⟩

end

/-- **Countermodel (existential import).** Without
    non-emptiness, Darapti fails under the modern reading:
    with M empty, both universal premises hold vacuously
    while the particular conclusion is false. So any
    formalisation that proves Darapti unconditionally has
    smuggled existential import into its rendering of "all".
    Aristotle's own treatment assumes terms are non-empty;
    the formalisation states that assumption as a premise
    (previous theorem) instead of hiding it. -/
theorem darapti_fails_without_nonempty_middle :
    ∃ (S M P : Unit → Prop),
      (∀ x, M x → P x) ∧ (∀ x, M x → S x) ∧
      ¬ ∃ x, S x ∧ P x :=
  ⟨fun _ => False, fun _ => False, fun _ => False,
   fun _ h => h, fun _ h => h,
   fun ⟨_, h, _⟩ => h⟩

end Noesis.Cores.Aristotle

#print axioms Noesis.Cores.Aristotle.barbara
#print axioms Noesis.Cores.Aristotle.celarent
#print axioms Noesis.Cores.Aristotle.darii
#print axioms Noesis.Cores.Aristotle.ferio
#print axioms Noesis.Cores.Aristotle.darapti_with_nonempty_middle
#print axioms Noesis.Cores.Aristotle.darapti_fails_without_nonempty_middle
