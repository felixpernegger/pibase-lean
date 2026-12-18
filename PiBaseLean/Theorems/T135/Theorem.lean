module

public import PiBaseLean.Bundled.Basic
public import PiBaseLean.Properties.P64.Bundled
public import PiBaseLean.Properties.P206.Bundled

@[expose] public section

universe u

open Set

namespace PiBase

/-- Play two policies against each other using the full history before each move. -/
private theorem exists_alternating_play {M : Type u}
    (a : ℕ → List M → M) (b : List M → M) :
    ∃ p : ℕ → M, (∀ n, p (2 * n) = a n (List.ofFun p (2 * n))) ∧
      ∀ n, p (2 * n + 1) = b (List.ofFun p (2 * n + 1)) := by
  let move (i : ℕ) (l : List M) := if i % 2 = 0 then a (i / 2) l else b l
  let hist : ℕ → List M := Nat.rec [] fun i l ↦ l ++ [move i l]
  let p (i : ℕ) := move i (hist i)
  have prefix_eq (i : ℕ) : List.ofFun p i = hist i := by
    induction i with
    | zero => rfl
    | succ i ih => rw [List.ofFun, ih]
  refine ⟨p, fun n ↦ ?_, fun n ↦ ?_⟩
  · rw [prefix_eq]
    simp [p, move]
  · rw [prefix_eq]
    simp [p, move, Nat.add_mod]

/-- Theorem T135. Play inside the next dense open set at each round, starting in
an arbitrary nonempty open set. A legal reply contains the point just marked,
so this is always possible until the opponent makes an illegal move. -/
theorem StronglyChoquetSpace.baireSpace {X : Type u} [TopologicalSpace X]
    [h : StronglyChoquetSpace X] : BaireSpace X := by
  classical
  constructor
  intro D ho hd
  refine dense_iff_inter_open.mpr fun U hu hne ↦ ?_
  let : Inhabited X := ⟨hne.some⟩
  obtain ⟨b, hb⟩ := h.strongly_choquet inferInstance
  -- On the empty history, choose within U instead of the whole space.
  let nextSet (n : ℕ) (l : List (X × Set X)) :=
    (l.getLastD (default, U)).2 ∩ D n
  -- The policy must also be defined on histories that already contain an illegal move.
  let a (n : ℕ) (l : List (X × Set X)) :=
    (Classical.epsilon (· ∈ nextSet n l), nextSet n l)
  obtain ⟨p, ha, hp⟩ := exists_alternating_play a b
  have common : (⋂ i, (p i).2).Nonempty := by
    apply nonempty_iff_ne_empty.mpr
    intro hempty
    apply hb p hp
    refine ⟨?_, Or.inr hempty⟩
    -- An illegal move by A must have been preceded by an illegal reply by B.
    -- Otherwise the immediately preceding reply is open and contains A’s last point.
    intro n bad
    by_contra noLoss
    apply bad
    have prev : IsOpen ((List.ofFun p (2 * n)).getLastD (default, U)).2 ∧
        ((List.ofFun p (2 * n)).getLastD (default, U)).2.Nonempty := by
      cases n with
      | zero => exact ⟨hu, hne⟩
      | succ k =>
        have legal := not_not.mp (fun hbad ↦ noLoss ⟨k, Nat.lt_succ_self k, hbad⟩)
        have last : (List.ofFun p (2 * k + 2)).getLastD (default, U) =
            (List.ofFun p (2 * k + 2)).getLastD (default, univ) := by
          rw [List.ofFun, List.getLastD_concat, List.getLastD_concat]
        rw [Nat.mul_succ, last]
        refine ⟨legal.1, ⟨_, legal.2.2.2 ?_⟩⟩
        rw [List.ofFun_length, ← Nat.mul_succ]
        exact even_two_mul _
    rw [List.ofFun_length, List.ofFun, List.getLastD_concat, List.dropLast_concat, ha]
    refine ⟨prev.1.inter (ho n), ?_, fun _ ↦ ?_,
      fun hEven ↦ (Nat.not_even_two_mul_add_one n hEven).elim⟩
    · apply inter_subset_left.trans
      cases n with
      | zero => exact subset_univ _
      | succ k => simp only [Nat.mul_succ, List.ofFun, List.getLastD_concat, Subset.rfl]
    · exact Classical.epsilon_spec ((hd n).inter_open_nonempty _ prev.1 prev.2)
  obtain ⟨x, hx⟩ := common
  have hit (n : ℕ) : x ∈ nextSet n (List.ofFun p (2 * n)) := by
    have he := mem_iInter.mp hx (2 * n)
    rw [ha] at he
    exact he
  exact ⟨x, (hit 0).1, mem_iInter.mpr fun n ↦ (hit n).2⟩

end PiBase

namespace PiBase.Formal

theorem T135 : P206 ≤ P64 := fun X _ h ↦ @StronglyChoquetSpace.baireSpace X _ h

end PiBase.Formal
