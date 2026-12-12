/-!
# Argument cores: Descartes, Anselm, Epicurus

Conditional derivations in the Crito style: conclusion
follows from explicit premises; contested premises are
hypotheses, flagged INTERPRETATION; countermodels show
which premise is load-bearing. Proving the derivation is
not endorsing the premises.
-/

namespace Noesis.Cores

/-! ## René Descartes — cogito

Dataset argument: "cogito and clear-and-distinct criterion"
(argument, medium load). Source: *Meditations*, Second
Meditation. Formalised structure: I think; thinking
requires a thinker who exists (INTERPRETATION: the bridge
premise Descartes treats as self-evident in the act of
thinking, stated here as a universal so it can be
challenged — e.g. by bundle/no-self views); therefore I
exist. The countermodel shows "I think" alone, without
the bridge, does not entail existence in this rendering:
the bridge is where the argument lives. -/

section Descartes
variable {Agent : Type} {Thinks Exists : Agent → Prop} {i : Agent}

/-- **Theorem (cogito, conditional).** If I think, and
    whatever thinks exists, then I exist. -/
theorem descartes_cogito
    (iThink : Thinks i)
    (thinkingRequiresThinker : ∀ a, Thinks a → Exists a) :
    Exists i :=
  thinkingRequiresThinker i iThink

end Descartes

/-- **Countermodel.** Thinking without the bridge premise is
    consistent with non-existence of the thinker, in this
    abstract rendering. Hence the bridge premise is
    indispensable and is the honest locus of dispute. -/
theorem cogito_needs_bridge :
    ∃ (Thinks Exists : Unit → Prop),
      Thinks () ∧ ¬ Exists () :=
  ⟨fun _ => True, fun _ => False, trivial, fun h => h⟩

/-! ## Anselm of Canterbury — ontological argument

Dataset argument: "ontological argument from that than
which nothing greater can be conceived" (argument, medium
load). Source: *Proslogion* ch. 2–3.
INTERPRETATION: greatness is an abstract relation
`Greater : Being → Being → Prop` with no assumed
properties except those stated; "exists in the intellect"
and "exists in reality" are predicates; the key premise —
a being existing in reality is greater than the same being
existing in the intellect alone — is stated as a universal
hypothesis (`realityGreater`), as is the definition of God
as that than which nothing greater can be conceived
(`nothingGreater`). The derivation is proved; both
premises are contested (Gaunilo, Kant) and are labelled,
not assumed as axioms. The countermodel shows the
reality-greater premise is load-bearing. -/

section Anselm
variable {Being : Type}
variable {InIntellect InReality : Being → Prop}
variable {Greater : Being → Being → Prop}
variable {god : Being}

/-- **Theorem (Anselm, conditional).** If God is in the
    intellect, a reality-existing counterpart can be
    conceived (`counterpartConceivable`: some being `b` in
    reality, alike in nature — `Alike b god`), existence in
    reality makes such a counterpart greater than God
    would be in the intellect alone (`realityGreater`,
    INTERPRETATION: Anselm's "greater" premise as a
    universal), and nothing greater than God can be
    conceived (`nothingGreater`, the definition), then God
    is in reality. The reductio is derived, not assumed:
    supposing God not in reality, the counterpart is
    greater, contradicting the definition. -/
theorem anselm_ontological
    {Alike : Being → Being → Prop}
    (_inIntellect : InIntellect god)
    (counterpartConceivable :
      ∃ b, InReality b ∧ Alike b god)
    (realityGreater :
      ∀ b, InReality b → Alike b god → ¬ InReality god →
        Greater b god)
    (nothingGreater : ¬ ∃ b, Greater b god) :
    InReality god := by
  by_cases h : InReality god
  · exact h
  · obtain ⟨b, hbReal, hbAlike⟩ := counterpartConceivable
    exact absurd ⟨b, realityGreater b hbReal hbAlike h⟩
      nothingGreater

end Anselm

/-- **Countermodel (Gaunilo point, abstract form).** Without
    the conceivable-greater premise, "in the intellect" plus
    "nothing greater" is consistent with not existing in
    reality. The same form would apply to a greatest
    conceivable island; blocking that parallel requires
    extra premises (e.g. Anselm's ch. 3 necessary existence)
    that are pending, not smuggled in here. -/
theorem anselm_needs_conceivable_greater :
    ∃ (InIntellect InReality : Unit → Prop)
      (Greater : Unit → Unit → Prop),
      InIntellect () ∧ (¬ ∃ b, Greater b ()) ∧ ¬ InReality () :=
  ⟨fun _ => True, fun _ => False, fun _ _ => False,
   trivial, fun ⟨_, h⟩ => h, fun h => h⟩

/-! ## Epicurus — death is nothing to us

Dataset argument: "Death is nothing to us argument from
sensation and non-existence" (rule-system, medium load).
Source: *Letter to Menoeceus*. Structure: harm to a subject
requires the subject to exist and be capable of sensation
(INTERPRETATION: "all good and evil consists in sensation"
rendered as a necessary condition on harm); in death the
subject does not exist / has no sensation; therefore death
is not a harm to the subject. The countermodel shows the
sensation premise is load-bearing: if harm without
sensation is allowed (e.g. deprivation accounts), the
conclusion fails in this rendering. -/

section Epicurus
variable {Subject State : Type}
variable {Harms : State → Subject → Prop}
variable {ExistsWithSensation : Subject → State → Prop}
variable {death : State} {s : Subject}

/-- **Theorem (Epicurus, conditional).** If harm requires an
    existing, sensing subject, and in death the subject does
    not exist with sensation, then death does not harm the
    subject. -/
theorem epicurus_death_is_nothing
    (harmRequiresSensation :
      ∀ st sub, Harms st sub → ExistsWithSensation sub st)
    (deathNoSensation : ¬ ExistsWithSensation s death) :
    ¬ Harms death s :=
  fun h => deathNoSensation (harmRequiresSensation death s h)

end Epicurus

/-- **Countermodel.** If harm without sensation is permitted,
    death can harm a non-sensing subject in this rendering;
    the sensation premise is indispensable. -/
theorem epicurus_needs_sensation_premise :
    ∃ (Harms : Unit → Unit → Prop)
      (ExistsWithSensation : Unit → Unit → Prop),
      Harms () () ∧ ¬ ExistsWithSensation () () :=
  ⟨fun _ _ => True, fun _ _ => False, trivial, fun h => h⟩

end Noesis.Cores

#print axioms Noesis.Cores.descartes_cogito
#print axioms Noesis.Cores.cogito_needs_bridge
#print axioms Noesis.Cores.anselm_ontological
#print axioms Noesis.Cores.anselm_needs_conceivable_greater
#print axioms Noesis.Cores.epicurus_death_is_nothing
#print axioms Noesis.Cores.epicurus_needs_sensation_premise
