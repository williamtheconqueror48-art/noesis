/-!
# Plato, *Crito* — obeying the city's law under an unjust verdict

Source text: Plato, *Crito*, translated by Benjamin Jowett
(public domain), Project Gutenberg eBook #1657.
Stephanus references below (48b, 49a–54e, …) are the standard
section numbers printed in modern editions; Jowett's Gutenberg
text does not print them, so they are supplied as locators only.

## What is proved here, and what is only read

PROVED (checked by the Lean kernel): that the conclusion
"escape is not permissible for Socrates" *follows from* the
premises stated in each theorem, by each of three strands
the dialogue itself offers — agreement, no-retaliation, and
the city-as-parent/educator strand (the Laws' "thrice wrong",
51d–e in Jowett's wording).

READ (not proved): the premises themselves. Every premise is a
hypothesis of a theorem, never an axiom. Where a premise goes
beyond what the text says outright — compressing a metaphor,
supplying a deontic bridge, or taking a side on a contested
reading — the comment says INTERPRETATION.

A countermodel at the end shows the load-bearing point
honestly: an unjust verdict plus "never do wrong" does *not*
by itself forbid escape. Escape must first be classified as
wrong (here: as breaking the agreement / injuring in return /
disobeying a parent-figure). That classification is exactly
where the dialogue's argumentative work happens, and exactly
where a critic should press.
-/

namespace Noesis.Crito

section

variable {Agent Action : Type}

/- `Wrong a x`: agent `a` does wrong (acts unjustly) in doing `x`.
    Jowett's vocabulary at 49a–c moves between "do wrong",
    "do evil", "injure" and "act unjustly"; Socrates explicitly
    identifies doing evil to another with injuring him (49c).
    INTERPRETATION: one predicate `Wrong` for that cluster. -/
variable {Wrong : Agent → Action → Prop}

/- `Permissible a x`: it is permissible (right) for `a` to do `x`.
    INTERPRETATION: the dialogue asks whether escape would be
    done "rightly" (48c); rendered here as a permissibility
    predicate, with no deontic logic assumed beyond the
    explicit bridge premises in `ought_to_remain`. -/
variable {Permissible : Agent → Action → Prop}

/- `Ought a x`: `a` ought to do `x`. Used only in the corollary,
    under explicit INTERPRETATION bridge premises.
    Note (12 Dec 2026): `Ought` and `Permissible` range over
    actions, not bare propositions, so the `propext` collapse
    that broke the first Apology model (see Apology.lean,
    "Modelling correction") does not apply here — distinct
    actions are not identified by propositional extensionality. -/
variable {Ought : Agent → Action → Prop}

/- `AgreedToObeyOrPersuade a`: `a` has entered the implied
    contract the Laws describe at 51d–52a: having stayed, with
    liberty to leave, he has agreed "in deed, and not in word
    only" (52d) to obey the city's commands or convince the
    city they are unjust ("persuade or obey", 51b–c). -/
variable {AgreedToObeyOrPersuade : Agent → Prop}

/- `EscapeWithoutConsent a x`: `x` is `a`'s escape from prison
    "without the consent of the Athenians" (48b–c).
    INTERPRETATION: escape is treated as *neither* obeying *nor*
    persuading. The dialogue argues this in narrative form
    (he neither obeys nor convinces, 51e); the formalisation
    takes it as one case-premise about this act. -/
variable {EscapeWithoutConsent : Agent → Action → Prop}

/- `BreaksAgreement a x`: doing `x` breaks `a`'s agreement
    with the city (the "covenants and agreements", 52d, 54c). -/
variable {BreaksAgreement : Agent → Action → Prop}

/- `InjuredBy b a`: `b` has injured `a`. Case instance below:
    the city, by its unjust sentence, has injured Socrates
    ("the state has injured us and given an unjust sentence",
    50c). -/
variable {InjuredBy : Agent → Agent → Prop}

/- `InjuresBy a b x`: in doing `x`, `a` injures `b`.
    Case instance: escape injures / overturns the Laws and
    the city "as far as in you lies" (50a–b). -/
variable {InjuresBy : Agent → Agent → Action → Prop}

/- `StandsAsParent b a`: `b` stands to `a` as parent (and
    educator). The Laws claim both roles: they brought him
    into the world, nurtured and educated him (50d–51c), so
    disobedience is "thrice wrong" (51d–e).
    INTERPRETATION: parent and educator are compressed into
    one relation; the text's third ground (agreement) is
    formalised separately as the first strand. -/
variable {StandsAsParent : Agent → Agent → Prop}

/- `DisobeysBy a b x`: in doing `x`, `a` disobeys `b`. -/
variable {DisobeysBy : Agent → Agent → Action → Prop}

variable {socrates city : Agent} {escape remain : Action}

/- The verdict against Socrates is unjust. A bare `Prop`:
    the formalisation needs only that this is *granted*,
    since the argument's point is that the conclusion
    survives granting it. -/
variable {UnjustVerdict : Prop}

/-! ## Strand 1 — agreement (50c–52d)

The Laws' reply to "the state has injured us and given an
unjust sentence" is a question: "was that our agreement with
you? or were you to abide by the sentence of the state?" (50c).
The agreement, on their telling, was not conditional on the
sentence being just. That non-conditionality is the contested
heart of the strand, so it is stated as its own premise and
flagged, not smuggled into a definition. -/

/--
**Theorem (agreement strand).** Even granting an unjust
verdict, escape is not permissible for Socrates — *provided*:

* `never_wrong` — wrongdoing is never permissible (49a–b:
  "we are never intentionally to do wrong"; "injustice is
  always an evil and dishonour to him who acts unjustly");
* `agreed` — Socrates entered the implied contract (51d–52d);
* `escape_without_consent` — this escape is without the
  Athenians' consent, neither obeying nor persuading (48b, 51e);
* `bound_despite_injustice` — INTERPRETATION (the load-bearing
  reading): the agreement binds even when the sentence is
  unjust, so escape under an unjust verdict still breaks it
  (the Laws' claim at 50c, taken at face value);
* `breaking_is_wrong` — breaking the agreement is doing wrong
  (49e–50a: "ought a man to do what he admits to be right, or
  ought he to betray the right?", applied to the agreement).

What is proved is the *derivation*. A reader who rejects
`bound_despite_injustice` — e.g. who holds that an unjust
verdict voids the contract — is untouched by this theorem,
and the formalisation says so rather than hiding it.
-/
theorem escape_not_permissible_via_agreement
    (never_wrong : ∀ a x, Wrong a x → ¬ Permissible a x)
    (agreed : AgreedToObeyOrPersuade socrates)
    (escape_without_consent : EscapeWithoutConsent socrates escape)
    (unjust_verdict : UnjustVerdict)
    (bound_despite_injustice :
      ∀ a x, AgreedToObeyOrPersuade a → EscapeWithoutConsent a x →
        UnjustVerdict → BreaksAgreement a x)
    (breaking_is_wrong :
      ∀ a x, BreaksAgreement a x → Wrong a x) :
    ¬ Permissible socrates escape :=
  never_wrong socrates escape
    (breaking_is_wrong socrates escape
      (bound_despite_injustice socrates escape
        agreed escape_without_consent unjust_verdict))

/-! ## Strand 2 — no retaliation (49b–d)

"We ought not to retaliate or render evil for evil to anyone,
whatever evil we may have suffered from him" (49d). This
strand needs no contract theory at all: it needs only that
escape injures the city in return for the injury of the
sentence. -/

/--
**Theorem (no-retaliation strand).** Even granting that the
city injured Socrates (the unjust sentence), escape is not
permissible — *provided* escape injures the city in return
(50a–b) and retaliatory injury is always wrong (49b–d),
together with `never_wrong` as above.
-/
theorem escape_not_permissible_via_no_retaliation
    (never_wrong : ∀ a x, Wrong a x → ¬ Permissible a x)
    (city_injured_socrates : InjuredBy city socrates)
    (escape_injures_city : InjuresBy socrates city escape)
    (no_retaliation :
      ∀ a b x, InjuredBy b a → InjuresBy a b x → Wrong a x) :
    ¬ Permissible socrates escape :=
  never_wrong socrates escape
    (no_retaliation socrates city escape
      city_injured_socrates escape_injures_city)

/-! ## Strand 3 — city as parent and educator (50d–51c)

"You are not on equal terms with us; nor can you think that
you have a right to do to us what we are doing to you" (50e);
the country is to be "either persuaded, or if not persuaded,
obeyed" (51b). INTERPRETATION: the a-fortiori move (if no
violence to a father, "much less" to one's country, 51c) is
compressed into the single premise `disobeying_parent_is_wrong`.
That compression is a real interpretive cost: the text argues
by analogy and degree, the formalisation by a universal rule. -/

/--
**Theorem (parent/educator strand).** Escape is not
permissible — *provided* the city stands as parent/educator
to Socrates (50d–51c), escape disobeys the city, disobeying
such a figure is wrong (INTERPRETATION: a-fortiori compressed
to a rule), and `never_wrong` as above.
-/
theorem escape_not_permissible_via_parent
    (never_wrong : ∀ a x, Wrong a x → ¬ Permissible a x)
    (city_as_parent : StandsAsParent city socrates)
    (escape_disobeys_city : DisobeysBy socrates city escape)
    (disobeying_parent_is_wrong :
      ∀ a b x, StandsAsParent b a → DisobeysBy a b x → Wrong a x) :
    ¬ Permissible socrates escape :=
  never_wrong socrates escape
    (disobeying_parent_is_wrong socrates city escape
      city_as_parent escape_disobeys_city)

/-! ## Corollary — ought to remain (needs deontic bridges)

"Not permissible to escape" does not by itself yield "ought
to remain and submit". Two extra premises are needed, both
flagged INTERPRETATION, because the dialogue frames a binary
choice ("if I am clearly right in escaping, then I will make
the attempt; but if not, I will abstain", 48c) without stating
a deontic calculus. -/

/--
**Theorem (ought to remain, conditional).** Given the
agreement strand's premises, plus

* `options_exhaustive` — INTERPRETATION: Socrates ought to
  escape or ought to remain (binary framing, 48c);
* `ought_implies_permissible` — INTERPRETATION: whatever he
  ought to do is permissible for him;

then Socrates ought to remain. Without the two bridge
premises, only the weaker "escape is not permissible" above
is claimed. This weakening is deliberate and documented.
-/
theorem ought_to_remain
    (never_wrong : ∀ a x, Wrong a x → ¬ Permissible a x)
    (agreed : AgreedToObeyOrPersuade socrates)
    (escape_without_consent : EscapeWithoutConsent socrates escape)
    (unjust_verdict : UnjustVerdict)
    (bound_despite_injustice :
      ∀ a x, AgreedToObeyOrPersuade a → EscapeWithoutConsent a x →
        UnjustVerdict → BreaksAgreement a x)
    (breaking_is_wrong :
      ∀ a x, BreaksAgreement a x → Wrong a x)
    (options_exhaustive : Ought socrates escape ∨ Ought socrates remain)
    (ought_implies_permissible :
      ∀ a x, Ought a x → Permissible a x) :
    Ought socrates remain := by
  have h_not : ¬ Permissible socrates escape :=
    escape_not_permissible_via_agreement never_wrong agreed
      escape_without_consent unjust_verdict
      bound_despite_injustice breaking_is_wrong
  cases options_exhaustive with
  | inl h_escape =>
      exact absurd (ought_implies_permissible socrates escape h_escape) h_not
  | inr h_remain => exact h_remain

end

/-! ## Honest limit — a countermodel

The unjust verdict alone does no work. Below is a concrete
model (one agent, one action) in which "never do wrong" holds
and the verdict is unjust, yet escape *is* permissible —
because in that model escape is not classified as wrong.
So the classification premises (agreement / retaliation /
parent strands) are indispensable; anyone who grants the
unjust verdict but denies that escape wrongs the city can
consistently permit escape. The dialogue's real burden is
exactly there, and the formalisation proves that burden
cannot be discharged by the other premises alone. -/

/--
**Theorem (countermodel / limit).** There is a model in which
wrongdoing is never permissible and the verdict is unjust,
yet escape is permissible. Hence those two premises alone do
not entail that escape is impermissible.
-/
theorem unjust_verdict_alone_does_not_forbid_escape :
    ∃ (Wrong' Permissible' : Unit → Unit → Prop) (Unjust' : Prop),
      (∀ a x, Wrong' a x → ¬ Permissible' a x) ∧
      Unjust' ∧
      Permissible' () () :=
  ⟨fun _ _ => False, fun _ _ => True, True,
   fun _ _ h => False.elim h, trivial, trivial⟩

end Noesis.Crito

-- Axiom audit: each main theorem must depend on no axioms
-- beyond Lean's standard ones (propext, Classical.choice,
-- Quot.sound) — and in fact these constructive proofs should
-- depend on none at all. Output is shown by `lake build`.
#print axioms Noesis.Crito.escape_not_permissible_via_agreement
#print axioms Noesis.Crito.escape_not_permissible_via_no_retaliation
#print axioms Noesis.Crito.escape_not_permissible_via_parent
#print axioms Noesis.Crito.ought_to_remain
#print axioms Noesis.Crito.unjust_verdict_alone_does_not_forbid_escape
