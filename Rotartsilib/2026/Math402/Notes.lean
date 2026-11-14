module

public import Mathlib
public import Rotartsilib.«2026».Preperiods
public import Rotartsilib.«2026».Math402.IntegralDomain
import all Rotartsilib.«2026».Math402.IntegralDomain


namespace M402

public section

theorem freshmans_dream {p : ℕ} (hp : Nat.Prime p) (x y : ZMod p) : (x + y)^p = x^p + y^p := by
  -- binomial theorem: p ∣ Binom p k for prime p (see HW1)
  let : Fact (Nat.Prime p) := ⟨hp⟩
  exact add_pow_char (R := ZMod p) x y p

end

section Ring
variable {R : Type*} [Ring R]

theorem isUnit_of_not_zeroDivisor [Finite R] {a : R} (ha : ¬ZeroDivisor a) : Unit a := by
  obtain ⟨b, hb⟩ := Finite.surjective_of_injective
    (fun x y h => mul_cancel ha h) (1 : R)
  change ∃ b : R, a * b = 1 ∧ b * a = 1
  refine ⟨b, hb, mul_cancel ha ?_⟩
  rw [← Rng.mul_assoc, hb, one_mul, mul_one]

end Ring

end M402
