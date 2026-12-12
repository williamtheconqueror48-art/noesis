/-!
# Plato, *Apology* — knowledge of ignorance (20c–23b)

Source text: Plato, *Apology*, translated by Benjamin Jowett
(public domain), Project Gutenberg eBook #1656.
Stephanus references are supplied as locators only; Jowett's
Gutenberg text does not print them.

The structure formalised: Chaerephon's oracle ("no man
wiser", 21a); Socrates' examination of politician, poets and
artisans; his verdict on the politician — "he knows nothing,
and thinks that he knows; I neither know nor think that I
know. In this latter particular, then, I seem to have
slightly the advantage of him" (21d); the artisans' real
craft knowledge "overshadowed" by thinking they know "all
sorts of high matters" (22d–e); and the interpretation:
"He, O men, is the wisest, who, like Socrates, knows that
his wisdom is in truth worth nothing" (23b).

## What is proved, and what is only read

PROVED: (i) the "slight advantage" follows from the stated
epistemic positions, matter by matter; (ii) "knows that he
does not know" is consistent (a concrete model) and, given
factivity of knowledge, excludes knowing the matter itself;
(iii) the advantage is domain-relative — craft knowledge
blocks it on craft matters while pretension creates it on
"high matters", so no global superiority follows; (iv) the
oracle's superlative follows only under an explicit bridge
premise connecting recognised ignorance to the wisdom
ordering, and a countermodel shows the advantage alone,
without that bridge, is consistent with the pretender being
wiser overall; (v) the intensional model below does not
collapse — two contents both true at the actual world can
differ in whether Socrates knows them.

READ: the premises, and every INTERPRETATION-flagged choice.
Note in particular that Jowett's Socrates does not utter the
slogan "I know that I know nothing" in that form; he says
"I know that I have no wisdom, small or great" (21b) and
"I neither know nor think that I know" (21d). The
formalisation models the structure, not the slogan.

## Modelling correction (12 December 2026)

The first published version of this file modelled
knowledge-that over bare propositions:
`KnowsThat : Person → Prop → Prop`. That model is broken,
and the break was found by a reader on X within an hour of
publication. Lean's propositional extensionality (`propext`)
identifies any two true propositions, so from
`KnowsThat socrates (¬ Knows socrates m)` — a true
proposition — one could rewrite the content to *every* true
proposition: Socrates would know every truth. That is the
classic coarse-grained-propositions collapse (logical
omniscience in its crudest form): if contents are bare
truth values, an attitude cannot distinguish one truth from
another.

The fix, adopting the reader's suggested direction, is to
index propositional content by worlds. Contents are now
intensions, `World → Prop`; matter-knowledge is likewise
world-indexed (`KnowsAt w p m`), and factivity is stated at
a designated actual world: `KnowsThat p φ → φ actual`.
Knowledge of ignorance is knowledge of the intension
`fun w => ¬ KnowsAt w socrates m` — true at the actual
world, but a different intension from, say, `fun _ => True`,
which is also true there. Two contents can agree at the
actual world and differ elsewhere, so `propext` no longer
identifies them and the collapse does not go through.
`coarse_grained_model_collapses` below proves the old model
really did collapse; `intensional_model_does_not_collapse`
exhibits a concrete intensional model in which Socrates
knows his ignorance and does not know an unrelated truth.
INTERPRETATION: worlds here are a modelling device for
fine-grained content, not a claim that Plato held a
possible-worlds semantics.
-/

namespace Noesis.Apology

section

variable {Person Matter World : Type}

/- `actual`: the designated actual world, at which factivity
    is evaluated and at which the examination of 21d–22e
    takes place. -/
variable {actual : World}

/- `KnowsAt w p m`: at world `w`, `p` knows matter `m`
    (knows, e.g., what is "really beautiful and good", 21d,
    or a craft, 22d). INTERPRETATION: knowledge is modelled
    as a relation to subject-matters, not only to
    propositions, because the text's comparisons are
    matter-by-matter (craft vs. "high matters"); and it is
    world-indexed so that propositional contents built from
    it are intensions, not bare truth values (see the
    modelling correction above). Propositional knowledge-that
    is separate (`KnowsThat` below), used for knowledge of
    ignorance. -/
variable {KnowsAt : World → Person → Matter → Prop}

/- `ThinksKnows p m`: `p` thinks he knows `m` ("thinks that
    he knows", 21d; "believed themselves to be the wisest of
    men in other things in which they were not wise", 22c).
    INTERPRETATION: "thinks he knows" is not assumed factive
    and not assumed to follow from knowing; the text's whole
    point is that the two come apart. It is a relation to
    matters, not to bare propositions, so the `propext`
    collapse does not apply to it. -/
variable {ThinksKnows : Person → Matter → Prop}

/- `KnowsThat p φ`: `p` knows that `φ`, where the content
    `φ : World → Prop` is an intension. Needed to state
    knowledge of ignorance without paradox-mongering and
    without collapse:
    `KnowsThat socrates (fun w => ¬ KnowsAt w socrates m)`.
    Factivity is a separate, explicit premise wherever used:
    `KnowsThat p φ → φ actual`. -/
variable {KnowsThat : Person → (World → Prop) → Prop}

/- `Wiser q p`: `q` is wiser than `p` (overall). The oracle
    denies this for every `q` against Socrates (21a). No
    properties of the ordering (transitivity etc.) are
    assumed, because the text argues none. -/
variable {Wiser : Person → Person → Prop}

variable {socrates other artisan : Person} {m craft high : Matter}

/-- The "slight advantage" of 21d, as a definition.
    INTERPRETATION: "better off than he is" / "slightly the
    advantage" is rendered as exactly this conjunction, for a
    fixed matter `m`: `p` neither knows nor thinks he knows,
    while `q` does not know but thinks he does. It is *not*
    defined as overall wisdom, and nothing in the definition
    compares different matters. The `Knows` argument is the
    actual-world slice `KnowsAt actual`. -/
def SocraticallyBetterOff {Person Matter : Type}
    (Knows ThinksKnows : Person → Matter → Prop)
    (p q : Person) (m : Matter) : Prop :=
  (¬ Knows p m ∧ ¬ ThinksKnows p m) ∧
  (¬ Knows q m ∧ ThinksKnows q m)

/--
**Theorem (the slight advantage, 21d).** If Socrates and the
other are both ignorant of `m` (at the actual world),
Socrates does not think he knows it, and the other thinks
he does, then Socrates has the Socratic advantage over the
other on `m`.

Honest note: given the definition above, this derivation is
short. Its value is not difficulty but explicitness — it
fixes exactly which three epistemic facts the advantage
rests on, so each can be challenged separately (e.g. is
Socrates really ignorant of `m`? does he really not think
he knows?).
-/
theorem slight_advantage
    (socrates_ignorant : ¬ KnowsAt actual socrates m)
    (socrates_not_pretending : ¬ ThinksKnows socrates m)
    (other_ignorant : ¬ KnowsAt actual other m)
    (other_pretending : ThinksKnows other m) :
    SocraticallyBetterOff (KnowsAt actual) ThinksKnows socrates other m :=
  ⟨⟨socrates_ignorant, socrates_not_pretending⟩,
   ⟨other_ignorant, other_pretending⟩⟩

/--
**Theorem (pretension is not knowledge of knowledge).**
Given factivity of knowledge-that at the actual world
(INTERPRETATION: a standard epistemic principle, not stated
in the text — `KnowsThat p φ → φ actual`), a pretender who
thinks he knows `m` but does not, does not know that he
knows `m`. His self-ascription of knowledge is itself not
knowledge. The content known-that is the intension
`fun w => KnowsAt w other m`.
-/
theorem pretender_does_not_know_that_he_knows
    (factivity : ∀ p φ, KnowsThat p φ → φ actual)
    (other_ignorant : ¬ KnowsAt actual other m)
    (_other_pretending : ThinksKnows other m) :
    ¬ KnowsThat other (fun w => KnowsAt w other m) :=
  fun h => other_ignorant (factivity other _ h)

/--
**Theorem (knowledge of ignorance excludes knowledge of the
matter).** Given factivity at the actual world
(INTERPRETATION, as above), if Socrates knows that he does
not know `m` — knows the intension
`fun w => ¬ KnowsAt w socrates m` — then he does not know
`m` at the actual world, and the two cannot hold together.
This is the formal content behind "I know that I have no
wisdom, small or great" (21b) read together with 23b: the
second-order knowledge is real knowledge, and its object is
a genuine first-order lack, not a disguised possession.
-/
theorem knows_ignorance_excludes_knowing
    (factivity : ∀ p φ, KnowsThat p φ → φ actual)
    (knows_ignorance :
      KnowsThat socrates (fun w => ¬ KnowsAt w socrates m)) :
    ¬ KnowsAt actual socrates m ∧
    ¬ (KnowsThat socrates (fun w => ¬ KnowsAt w socrates m) ∧
       KnowsAt actual socrates m) :=
  ⟨factivity socrates _ knows_ignorance,
   fun h => (factivity socrates _ h.1) h.2⟩

/--
**Theorem (domain-relativity; the artisans, 22d–e).** The
artisan really knows his craft, where Socrates is ignorant;
both are ignorant of the "high matters", where the artisan
thinks he knows and Socrates does not. Then Socrates has
the advantage on the high matters and does *not* have it on
the craft. So the Apology structure yields no global
superiority: advantage is indexed to a matter, and real
first-order knowledge (the craft) defeats it where it
exists. The text's "overshadowed" (22e) is a judgement
about overall worth; the formalisation proves only the
matter-indexed facts and leaves the weighing to the reader.
-/
theorem advantage_is_domain_relative
    (artisan_knows_craft : KnowsAt actual artisan craft)
    (_socrates_ignorant_craft : ¬ KnowsAt actual socrates craft)
    (_socrates_not_pretending_craft : ¬ ThinksKnows socrates craft)
    (socrates_ignorant_high : ¬ KnowsAt actual socrates high)
    (socrates_not_pretending_high : ¬ ThinksKnows socrates high)
    (artisan_ignorant_high : ¬ KnowsAt actual artisan high)
    (artisan_pretending_high : ThinksKnows artisan high) :
    SocraticallyBetterOff (KnowsAt actual) ThinksKnows socrates artisan high ∧
    ¬ SocraticallyBetterOff (KnowsAt actual) ThinksKnows socrates artisan craft :=
  ⟨slight_advantage socrates_ignorant_high
     socrates_not_pretending_high
     artisan_ignorant_high artisan_pretending_high,
   fun h => h.2.1 artisan_knows_craft⟩

/--
**Theorem (oracle, conditional form, 21a + 23b).** Socrates
himself presents 23b as an *interpretation* of the oracle
("by his answer he intends to show…"), not a deduction from
it. Accordingly the superlative is proved only conditionally:
*provided* a bridge premise (INTERPRETATION, supplied by the
formaliser, not stated as a universal in the text) that
whoever has the Socratic advantage on a matter is not
outranked in wisdom by the pretender on that matter, the
pretender is not wiser than Socrates. The countermodel
below shows the bridge cannot be dropped.
-/
theorem pretender_not_wiser_given_bridge
    (socrates_ignorant : ¬ KnowsAt actual socrates m)
    (socrates_not_pretending : ¬ ThinksKnows socrates m)
    (other_ignorant : ¬ KnowsAt actual other m)
    (other_pretending : ThinksKnows other m)
    (bridge :
      ∀ p q (mm : Matter),
        SocraticallyBetterOff (KnowsAt actual) ThinksKnows p q mm →
        ¬ Wiser q p) :
    ¬ Wiser other socrates :=
  bridge socrates other m
    (slight_advantage socrates_ignorant socrates_not_pretending
      other_ignorant other_pretending)

end

/-! ## Consistency, collapse, and limits — concrete models

Small models, checked by the kernel, marking exactly what
the structure does and does not commit us to — including
why the original coarse-grained model had to go. -/

/--
**Theorem (the coarse-grained model collapses).** This is
the bug in the first published version, stated and proved
so it stays on the record. If knowledge-that takes bare
propositions (`Person → Prop → Prop`), then knowing any one
true proposition is knowing every true proposition:
`propext` identifies the two contents, and rewriting along
that identification transports the knowledge. Applied to
knowledge of ignorance, Socrates would know every truth.
No attitude over bare `Prop` contents can distinguish one
truth from another; contents must be finer-grained than
truth values. (This theorem uses `propext` deliberately —
that is the point — and its axiom audit shows it.)
-/
theorem coarse_grained_model_collapses
    {Person : Type} (KnowsThat₀ : Person → Prop → Prop)
    (p : Person) {q r : Prop} (hq : q) (hr : r)
    (h : KnowsThat₀ p q) :
    KnowsThat₀ p r := by
  have hqr : q = r := propext ⟨fun _ => hr, fun _ => hq⟩
  rwa [hqr] at h

/--
**Theorem (knowledge of ignorance is consistent, intensional
model).** There is a model — one person, one matter, two
worlds, the matter known only at the non-actual world, and
knowledge-that of exactly the ignorance intension — in
which the person knows that he does not know the matter,
does not know the matter at the actual world, and
knowledge-that is factive at the actual world. So "knows
that he does not know" is not self-contradictory, and needs
no paradoxical self-reference to state.
-/
theorem knowledge_of_ignorance_consistent :
    ∃ (World : Type) (actual : World)
      (KnowsAt' : World → Unit → Unit → Prop)
      (KnowsThat' : Unit → (World → Prop) → Prop),
      (∀ p φ, KnowsThat' p φ → φ actual) ∧
      KnowsThat' () (fun w => ¬ KnowsAt' w () ()) ∧
      ¬ KnowsAt' actual () () :=
  ⟨Bool, false,
   fun w _ _ => w = true,
   fun _ φ => φ = (fun w => ¬ w = true),
   fun _ _ h => by rw [h]; decide,
   rfl,
   by decide⟩

/--
**Theorem (the intensional model does not collapse).**
Non-collapse witness. In the same two-world model, the
ignorance intension `fun w => ¬ KnowsAt' w () ()` and the
trivial intension `fun _ => True` are *both* true at the
actual world, yet Socrates knows the first and does not
know the second, and the two intensions are distinct —
they differ at the non-actual world, where the matter is
known. So the `propext` rewrite that sank the coarse-grained
model no longer goes through: knowing one actual truth is
not knowing every actual truth. Knowledge of ignorance no
longer makes Socrates omniscient.
-/
theorem intensional_model_does_not_collapse :
    ∃ (World : Type) (actual : World)
      (KnowsAt' : World → Unit → Unit → Prop)
      (KnowsThat' : Unit → (World → Prop) → Prop)
      (φ ψ : World → Prop),
      (∀ p χ, KnowsThat' p χ → χ actual) ∧
      φ = (fun w => ¬ KnowsAt' w () ()) ∧
      φ actual ∧ ψ actual ∧
      KnowsThat' () φ ∧ ¬ KnowsThat' () ψ ∧
      φ ≠ ψ :=
  ⟨Bool, false,
   fun w _ _ => w = true,
   fun _ χ => χ = (fun w => ¬ w = true),
   (fun w => ¬ w = true),
   (fun _ => True),
   fun _ _ h => by rw [h]; decide,
   rfl,
   by decide,
   trivial,
   rfl,
   fun h => by
     have htrue := congrFun h true
     simp at htrue,
   fun h => by
     have htrue := congrFun h true
     simp at htrue⟩

/--
**Theorem (countermodel / limit).** Without the bridge
premise, the Socratic advantage is consistent with the
pretender being wiser overall. Model: two persons
(`false` = Socrates, `true` = the other), one matter,
neither knows it, only the other thinks he does, yet the
other is wiser. Hence the oracle's superlative does *not*
follow from the examination results alone; Socrates'
interpretation at 23b adds a substantive claim about what
wisdom is, and the formalisation isolates that addition
instead of absorbing it.
-/
theorem advantage_alone_does_not_yield_oracle :
    ∃ (Knows' ThinksKnows' : Bool → Unit → Prop)
      (Wiser' : Bool → Bool → Prop),
      SocraticallyBetterOff Knows' ThinksKnows' false true () ∧
      Wiser' true false :=
  ⟨fun _ _ => False, fun p _ => p = true,
   fun q p => q = true ∧ p = false,
   ⟨⟨fun h => h, by decide⟩, ⟨fun h => h, rfl⟩⟩,
   ⟨rfl, rfl⟩⟩

end Noesis.Apology

-- Axiom audit (see Crito.lean): standard Lean axioms only,
-- ideally none. `coarse_grained_model_collapses` uses
-- `propext` deliberately: exhibiting the collapse is its
-- whole content. Output is shown by `lake build`.
#print axioms Noesis.Apology.slight_advantage
#print axioms Noesis.Apology.pretender_does_not_know_that_he_knows
#print axioms Noesis.Apology.knows_ignorance_excludes_knowing
#print axioms Noesis.Apology.advantage_is_domain_relative
#print axioms Noesis.Apology.pretender_not_wiser_given_bridge
#print axioms Noesis.Apology.coarse_grained_model_collapses
#print axioms Noesis.Apology.knowledge_of_ignorance_consistent
#print axioms Noesis.Apology.intensional_model_does_not_collapse
#print axioms Noesis.Apology.advantage_alone_does_not_yield_oracle
