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
wiser overall.

READ: the premises, and every INTERPRETATION-flagged choice.
Note in particular that Jowett's Socrates does not utter the
slogan "I know that I know nothing" in that form; he says
"I know that I have no wisdom, small or great" (21b) and
"I neither know nor think that I know" (21d). The
formalisation models the structure, not the slogan.
-/

namespace Noesis.Apology

section

variable {Person Matter : Type}

/- `Knows p m`: `p` knows matter `m` (knows, e.g., what is
    "really beautiful and good", 21d, or a craft, 22d).
    INTERPRETATION: knowledge is modelled as a relation to
    subject-matters, not only to propositions, because the
    text's comparisons are matter-by-matter (craft vs.
    "high matters"). Propositional knowledge-that is separate
    (`KnowsThat` below), used for knowledge of ignorance. -/
variable {Knows : Person → Matter → Prop}

/- `ThinksKnows p m`: `p` thinks he knows `m` ("thinks that
    he knows", 21d; "believed themselves to be the wisest of
    men in other things in which they were not wise", 22c).
    INTERPRETATION: "thinks he knows" is not assumed factive
    and not assumed to follow from knowing; the text's whole
    point is that the two come apart. -/
variable {ThinksKnows : Person → Matter → Prop}

/- `KnowsThat p q`: `p` knows that `q`. Needed to state
    knowledge of ignorance without paradox-mongering:
    `KnowsThat socrates (¬ Knows socrates m)`. -/
variable {KnowsThat : Person → Prop → Prop}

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
    compares different matters. -/
def SocraticallyBetterOff {Person Matter : Type}
    (Knows ThinksKnows : Person → Matter → Prop)
    (p q : Person) (m : Matter) : Prop :=
  (¬ Knows p m ∧ ¬ ThinksKnows p m) ∧
  (¬ Knows q m ∧ ThinksKnows q m)

/--
**Theorem (the slight advantage, 21d).** If Socrates and the
other are both ignorant of `m`, Socrates does not think he
knows it, and the other thinks he does, then Socrates has
the Socratic advantage over the other on `m`.

Honest note: given the definition above, this derivation is
short. Its value is not difficulty but explicitness — it
fixes exactly which three epistemic facts the advantage
rests on, so each can be challenged separately (e.g. is
Socrates really ignorant of `m`? does he really not think
he knows?).
-/
theorem slight_advantage
    (socrates_ignorant : ¬ Knows socrates m)
    (socrates_not_pretending : ¬ ThinksKnows socrates m)
    (other_ignorant : ¬ Knows other m)
    (other_pretending : ThinksKnows other m) :
    SocraticallyBetterOff Knows ThinksKnows socrates other m :=
  ⟨⟨socrates_ignorant, socrates_not_pretending⟩,
   ⟨other_ignorant, other_pretending⟩⟩

/--
**Theorem (pretension is not knowledge of knowledge).**
Given factivity of knowledge-that (INTERPRETATION: a
standard epistemic principle, not stated in the text —
`KnowsThat p q → q`), a pretender who thinks he knows `m`
but does not, does not know that he knows `m`. His
self-ascription of knowledge is itself not knowledge.
-/
theorem pretender_does_not_know_that_he_knows
    (factivity : ∀ p q, KnowsThat p q → q)
    (other_ignorant : ¬ Knows other m)
    (_other_pretending : ThinksKnows other m) :
    ¬ KnowsThat other (Knows other m) :=
  fun h => other_ignorant (factivity other _ h)

/--
**Theorem (knowledge of ignorance excludes knowledge of the
matter).** Given factivity (INTERPRETATION, as above), if
Socrates knows that he does not know `m`, then he does not
know `m` — and the two cannot hold together. This is the
formal content behind "I know that I have no wisdom, small
or great" (21b) read together with 23b: the second-order
knowledge is real knowledge, and its object is a genuine
first-order lack, not a disguised possession.
-/
theorem knows_ignorance_excludes_knowing
    (factivity : ∀ p q, KnowsThat p q → q)
    (knows_ignorance : KnowsThat socrates (¬ Knows socrates m)) :
    ¬ Knows socrates m ∧
    ¬ (KnowsThat socrates (¬ Knows socrates m) ∧ Knows socrates m) :=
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
    (artisan_knows_craft : Knows artisan craft)
    (_socrates_ignorant_craft : ¬ Knows socrates craft)
    (_socrates_not_pretending_craft : ¬ ThinksKnows socrates craft)
    (socrates_ignorant_high : ¬ Knows socrates high)
    (socrates_not_pretending_high : ¬ ThinksKnows socrates high)
    (artisan_ignorant_high : ¬ Knows artisan high)
    (artisan_pretending_high : ThinksKnows artisan high) :
    SocraticallyBetterOff Knows ThinksKnows socrates artisan high ∧
    ¬ SocraticallyBetterOff Knows ThinksKnows socrates artisan craft :=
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
    (socrates_ignorant : ¬ Knows socrates m)
    (socrates_not_pretending : ¬ ThinksKnows socrates m)
    (other_ignorant : ¬ Knows other m)
    (other_pretending : ThinksKnows other m)
    (bridge :
      ∀ p q (mm : Matter), SocraticallyBetterOff Knows ThinksKnows p q mm → ¬ Wiser q p) :
    ¬ Wiser other socrates :=
  bridge socrates other m
    (slight_advantage socrates_ignorant socrates_not_pretending
      other_ignorant other_pretending)

end

/-! ## Consistency and limits — concrete models

Two small models, checked by the kernel, marking exactly
what the structure does and does not commit us to. -/

/--
**Theorem (knowledge of ignorance is consistent).** There is
a model — one person, one matter, knowing nothing, with
knowledge-that taken as truth of the proposition known —
in which the person knows that he does not know the matter,
does not know the matter, and knowledge-that is factive.
So "knows that he does not know" is not self-contradictory,
and needs no paradoxical self-reference to state.
-/
theorem knowledge_of_ignorance_consistent :
    ∃ (Knows' : Unit → Unit → Prop) (KnowsThat' : Unit → Prop → Prop),
      (∀ p q, KnowsThat' p q → q) ∧
      KnowsThat' () (¬ Knows' () ()) ∧
      ¬ Knows' () () :=
  ⟨fun _ _ => False, fun _ q => q,
   fun _ _ h => h, fun h => h, fun h => h⟩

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
-- ideally none. Output is shown by `lake build`.
#print axioms Noesis.Apology.slight_advantage
#print axioms Noesis.Apology.pretender_does_not_know_that_he_knows
#print axioms Noesis.Apology.knows_ignorance_excludes_knowing
#print axioms Noesis.Apology.advantage_is_domain_relative
#print axioms Noesis.Apology.pretender_not_wiser_given_bridge
#print axioms Noesis.Apology.knowledge_of_ignorance_consistent
#print axioms Noesis.Apology.advantage_alone_does_not_yield_oracle
