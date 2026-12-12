/-!
# NOESIS formalisation framework

Core types for the accounting of the whole dataset:
634 philosophers, 1,334 corpus text rows (snapshot
2026-12-12), and every argument identified in those texts,
formalised in batches over a long horizon.

## Status discipline (absolute)

* `proved` — a Lean theorem, kernel-checked by `lake build`,
  with no `sorry`/`admit` and no axiom that assumes the
  conclusion or a contested premise. Contested premises
  appear only as explicit theorem hypotheses, flagged
  INTERPRETATION in comments where they go beyond the text.
  Proving `True`, or restating a premise as the conclusion
  without derivation, does not count as `proved`.
* `statement` — premises and conclusion formalised as Lean
  propositions/structures (`FormalStatement` below); the
  proof obligation is stated, open, and labelled. Nothing
  at this tier is claimed proved.
* `pending` — a structured record only. Statement
  formalisation is blocked or not yet attempted, for a
  reason stated in the record (not yet hand-read against
  the source text; translation/copyright route unresolved;
  interpretation load; fragmentary transmission; …).

A record's status is a claim about *our* work, never about
the philosopher. `pending` is the honest default for every
generated record; only hand-deepened batches move an
argument to `statement` or `proved`.
-/

namespace Noesis

/-- Formalisation status of one argument. -/
inductive ClaimStatus where
  | proved
  | statement
  | pending
deriving DecidableEq, Repr, Inhabited

namespace ClaimStatus

def toString : ClaimStatus → String
  | .proved => "PROVED"
  | .statement => "STATEMENT"
  | .pending => "PENDING"

/-- Depth ranking, for "best status" summaries only.
    Higher is deeper. This orders our work, not truth. -/
def depth : ClaimStatus → Nat
  | .proved => 2
  | .statement => 1
  | .pending => 0

/-- The deeper of two statuses. -/
def best (a b : ClaimStatus) : ClaimStatus :=
  if a.depth ≥ b.depth then a else b

theorem best_proved_left (s : ClaimStatus) :
    best .proved s = .proved := by
  cases s <;> rfl

theorem best_pending_right (s : ClaimStatus) :
    best s .pending = s := by
  cases s <;> rfl

end ClaimStatus

/-- Dataset formalisation-type classification. -/
inductive FormalisationType where
  | formalSystem
  | ruleSystem
  | argument
  | dialogueArgument
deriving DecidableEq, Repr, Inhabited

namespace FormalisationType

def toString : FormalisationType → String
  | .formalSystem => "formal-system"
  | .ruleSystem => "rule-system"
  | .argument => "argument"
  | .dialogueArgument => "dialogue-argument"

/-- Batch priority: formal systems first, then rule systems,
    then dialogue arguments, then general arguments.
    Lower is earlier. Within a type, lower interpretation
    load and archived translations come first (see README). -/
def batchPriority : FormalisationType → Nat
  | .formalSystem => 0
  | .ruleSystem => 1
  | .dialogueArgument => 2
  | .argument => 3

end FormalisationType

/-- How much interpretive work statement formalisation is
    expected to need, per the dataset snapshot. -/
inductive InterpretationLoad where
  | low
  | medium
  | high
deriving DecidableEq, Repr, Inhabited

namespace InterpretationLoad

def toString : InterpretationLoad → String
  | .low => "low"
  | .medium => "medium"
  | .high => "high"

def batchPriority : InterpretationLoad → Nat
  | .low => 0
  | .medium => 1
  | .high => 2

end InterpretationLoad

/-- One philosopher in the merged dataset (634 rows). -/
structure PhilosopherRecord where
  /-- Stable kebab-case identifier used in `status.json`. -/
  slug : String
  mergedNumber : Nat
  name : String
  dates : String
  region : String
  traditionOrSchool : String
  keyTexts : List String
  formalisationType : FormalisationType
  interpretationLoad : InterpretationLoad
  sourceLanguage : String
  /-- Dataset field: `yes` / `partial` / `no` / `unknown`. -/
  publicDomainTranslation : String
  /-- Corpus-index rows for this philosopher. -/
  corpusTextRows : Nat
  /-- Of those, rows with an archived lawful text. -/
  archivedTextRows : Nat
deriving Repr

/-- One corpus-index text row (1,334 rows). Every row carries
    a formalisation record, even where argument inventory is
    still pending. Keyed by philosopher slug + title + edition. -/
structure TextRecord where
  philosopherSlug : String
  title : String
  edition : String
  translator : String
  language : String
  /-- Corpus status, e.g. `ARCHIVED_TEXT`,
      `METADATA_ONLY_COPYRIGHT`, `NO_LAWFUL_EDITION_FOUND`,
      `LOST_OR_FRAGMENTARY`. Copyright/metadata-only and
      untranslated texts are inventoried from lawful
      metadata/scholarship only. -/
  corpusStatus : String
  licenceBasis : String
  /-- Local corpus path, or empty if no archived text.
      The formalisation never copies corpus texts. -/
  localPath : String
  /-- Arguments identified in this text so far, by title.
      Grows batch by batch; empty means inventory pending,
      for the reason in `inventoryNote`. -/
  argumentInventory : List String
  inventoryStatus : ClaimStatus
  inventoryNote : String
deriving Repr

/-- One identified argument, at whatever depth reached. -/
structure ArgumentRecord where
  /-- Argument title, as in the dataset or hand-deepened. -/
  title : String
  philosopherSlug : String
  /-- Source text title, or empty if not yet pinned to a text. -/
  sourceText : String
  /-- Premises in plain language. Empty at `pending` tier:
      premises have not yet been extracted by hand-reading,
      and inventing them would be pseudo-formalisation. -/
  premises : List String
  /-- Conclusion in plain language, or empty at `pending`. -/
  conclusion : String
  interpretationNotes : String
  status : ClaimStatus
  /-- For `proved`: Lean theorem names. For `statement`:
      the open proof obligation. For `pending`: the reason. -/
  proofObligationOrReason : String
deriving Repr

/-- A rule system (Stoic indemonstrables, harm principle,
    rectification of names, …) as an explicit rule list. -/
structure RuleSystem where
  name : String
  philosopherSlug : String
  sourceText : String
  rules : List String
  interpretationNotes : String
  status : ClaimStatus
deriving Repr

/-- STATEMENT tier: premises and conclusion as Lean
    propositions. The proof obligation is `ProofObligation`
    below — stated, open, labelled; never claimed proved
    until a theorem of that type is checked. -/
structure FormalStatement where
  title : String
  philosopherSlug : String
  sourceText : String
  premises : List Prop
  conclusion : Prop
  interpretationNotes : String

namespace FormalStatement

/-- The open obligation for a statement-tier formalisation:
    derive the conclusion from all stated premises.
    Defining this type proves nothing; a `proved` claim
    requires a checked term of this type (or of the
    equivalent explicit-premise theorem form used in the
    hand-written cores). -/
def ProofObligation (s : FormalStatement) : Prop :=
  (∀ p ∈ s.premises, p) → s.conclusion

/-- Every statement-tier record is, by construction, not yet
    a proof: its status is fixed at `statement` until a
    separate checked theorem exists. -/
def status (_ : FormalStatement) : ClaimStatus := .statement

theorem status_is_statement (s : FormalStatement) :
    s.status = .statement := rfl

end FormalStatement

/-- Counts by status, for summaries. -/
structure StatusCounts where
  proved : Nat
  statement : Nat
  pending : Nat
deriving Repr, DecidableEq

namespace StatusCounts

def total (c : StatusCounts) : Nat :=
  c.proved + c.statement + c.pending

def add (c : StatusCounts) : ClaimStatus → StatusCounts
  | .proved => { c with proved := c.proved + 1 }
  | .statement => { c with statement := c.statement + 1 }
  | .pending => { c with pending := c.pending + 1 }

def ofArguments (args : List ArgumentRecord) : StatusCounts :=
  args.foldl (fun c a => c.add a.status) ⟨0, 0, 0⟩

theorem total_add_proved (c : StatusCounts) :
    (c.add .proved).total = c.total + 1 := by
  simp [add, total]; omega

theorem total_add_statement (c : StatusCounts) :
    (c.add .statement).total = c.total + 1 := by
  simp [add, total]; omega

theorem total_add_pending (c : StatusCounts) :
    (c.add .pending).total = c.total + 1 := by
  simp [add, total]; omega

end StatusCounts

end Noesis

-- Axiom audit for framework theorems.
#print axioms Noesis.ClaimStatus.best_proved_left
#print axioms Noesis.FormalStatement.status_is_statement
#print axioms Noesis.StatusCounts.total_add_proved
