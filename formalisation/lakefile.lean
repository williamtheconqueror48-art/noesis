import Lake
open Lake DSL

package «noesis-formalisation» where
  -- No external dependencies. Plain Lean 4 core logic only:
  -- the arguments formalised here need no mathematics library,
  -- and avoiding Mathlib keeps the check fast and auditable.

@[default_target]
lean_lib Noesis where
  roots := #[`Noesis]
