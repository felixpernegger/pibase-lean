module

public import Mathlib.Basic.Finite.Defs
public import Mathlib.Topology.Defs.Basic

@[expose] public section

namespace PiBase

/- 222. Has cofinite topology -/
class HasCofiniteTopology (X : Type u) [TopologicalSpace X] : Prop where
  open_iff_cofinite (s : Set X) : IsOpen s ↔ s.Nonempty → sᶜ.Finite

end PiBase
