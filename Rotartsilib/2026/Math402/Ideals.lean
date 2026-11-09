module

public import Rotartsilib.«2026».Math402.BasicRings
-- public import Mathlib

@[expose] public section
namespace M402

universe u v

-- #check Submodule.hasQuotient

variable (R : Type u) [Rng R]

--- (Left) ideals.
structure Ideal where
  has : R → Prop
  has_zero : has 0
  has_neg : ∀{a : R}, has a → has (-a)
  mul_closed : ∀(i a : R), has i → has (a * i)
  add_closed : ∀(a b : R), has a → has b → has (a + b)

variable {R} (I : Ideal R)

def Ideal.equiv : R → R → Prop :=
  fun a b ↦ I.has (a + -b)

def Ideal.subtype := Subtype I.has

theorem Ideal.equiv.equivalence : Equivalence (I.equiv) where
  refl := by
    intro x
    rw [Ideal.equiv, Rng.add_neg]
    exact I.has_zero
  symm := by
    intro x y h
    rw [Ideal.equiv] at *
    simpa [neg_distrib, Rng.add_comm] using I.has_neg h
  trans := by
    intro x y z h₁ h₂
    rw [Ideal.equiv] at *
    have h := I.add_closed _ _ h₁ h₂
    conv at h =>
      right; rw [Rng.add_assoc];
      right; rw [← Rng.add_assoc];
    simpa [add_neg] using h

instance instRngIdeal : Rng I.subtype where
  add a b := Subtype.mk (a.val + b.val) <|
    I.add_closed _ _ a.property b.property
  mul a b := Subtype.mk (a.val * b.val) <|
    I.mul_closed _ _ b.property
  zero := Subtype.mk 0 I.has_zero
  neg a :=
    Subtype.mk (-a.val) <| I.has_neg a.property
  add_zero a :=
    Subtype.ext (Rng.add_zero a.val)
  add_comm a b :=
    Subtype.ext (Rng.add_comm a.val b.val)
  add_assoc a b c :=
    Subtype.ext (Rng.add_assoc a.val b.val c.val)
  mul_assoc a b c :=
    Subtype.ext (Rng.mul_assoc a.val b.val c.val)
  left_distrib a b c :=
    Subtype.ext (Rng.left_distrib a.val b.val c.val)
  right_distrib a b c :=
    Subtype.ext (Rng.right_distrib a.val b.val c.val)
  add_neg a :=
    Subtype.ext (Rng.add_neg a.val)

def Ideal.setoid : Setoid R where
  r := I.equiv
  iseqv := Ideal.equiv.equivalence I

def Ideal.Quotient := _root_.Quotient I.setoid

class Ideal.IsTwoSided : Prop where
  mul_closed_right : ∀ (i a : R), I.has i → I.has (i * a)

instance instIsTwoSidedIdeal {R : Type u} [CommRng R] (I : Ideal R) : I.IsTwoSided where
  mul_closed_right i a h := by
    simpa [CommRng.mul_comm] using I.mul_closed i a h

theorem Ideal.equiv.add {a b c d : R} (h₁ : I.equiv a b) (h₂ : I.equiv c d) :
    I.equiv (a + c) (b + d) := by
  simpa [Ideal.equiv, neg_distrib, Rng.add_assoc, Rng.add_comm, add_left_comm]
    using I.add_closed _ _ h₁ h₂

theorem Ideal.equiv.neg {a b : R} (h : I.equiv a b) : I.equiv (-a) (-b) := by
  simpa [Ideal.equiv, neg_distrib] using I.has_neg h

theorem Ideal.equiv.mul [I.IsTwoSided] {a b c d : R}
    (h₁ : I.equiv a b) (h₂ : I.equiv c d) : I.equiv (a * c) (b * d) := by
  have h := I.add_closed _ _
    (Ideal.IsTwoSided.mul_closed_right (I := I) _ c h₁)
    (I.mul_closed _ b h₂)
  have cancel (x y : R) : -x + (x + y) = y := by
    rw [← Rng.add_assoc, neg_add, zero_add]
  simpa [Ideal.equiv, Rng.right_distrib, Rng.left_distrib, neg_mul, mul_neg,
    Rng.add_assoc, cancel] using h


/-- The canonical map sending an element to its coset. -/
def Ideal.mkQuotient (a : R) : I.Quotient := _root_.Quotient.mk I.setoid a

theorem Ideal.mkQuotient_eq_iff (a b : R) :
    I.mkQuotient a = I.mkQuotient b ↔ I.has (a + -b) :=
  ⟨_root_.Quotient.exact, fun h => _root_.Quotient.sound (s := I.setoid) h⟩

instance instAddQuotientIdeal : Add I.Quotient where
  add := _root_.Quotient.lift₂ (fun a b => I.mkQuotient (a + b))
    (fun _ _ _ _ h₁ h₂ => _root_.Quotient.sound (Ideal.equiv.add I h₁ h₂))

instance instZeroQuotientIdeal : Zero I.Quotient where
  zero := I.mkQuotient 0

instance instNegQuotientIdeal : Neg I.Quotient where
  neg := _root_.Quotient.lift (fun a => I.mkQuotient (-a))
    (fun _ _ h => _root_.Quotient.sound (Ideal.equiv.neg I h))

instance instMulQuotientIdeal [I.IsTwoSided] : Mul I.Quotient where
  mul := _root_.Quotient.lift₂ (fun a b => I.mkQuotient (a * b))
    (fun _ _ _ _ h₁ h₂ => _root_.Quotient.sound (Ideal.equiv.mul I h₁ h₂))

instance instRngQuotientIdeal [I.IsTwoSided] : Rng I.Quotient where
  add_zero a := _root_.Quotient.inductionOn a
    (fun a => congrArg I.mkQuotient (Rng.add_zero a))
  add_comm a b := _root_.Quotient.inductionOn₂ a b
    (fun a b => congrArg I.mkQuotient (Rng.add_comm a b))
  add_assoc a b c := _root_.Quotient.inductionOn₃ a b c
    (fun a b c => congrArg I.mkQuotient (Rng.add_assoc a b c))
  mul_assoc a b c := _root_.Quotient.inductionOn₃ a b c
    (fun a b c => congrArg I.mkQuotient (Rng.mul_assoc a b c))
  left_distrib a b c := _root_.Quotient.inductionOn₃ a b c
    (fun a b c => congrArg I.mkQuotient (Rng.left_distrib a b c))
  right_distrib a b c := _root_.Quotient.inductionOn₃ a b c
    (fun a b c => congrArg I.mkQuotient (Rng.right_distrib a b c))
  add_neg a := _root_.Quotient.inductionOn a
    (fun a => congrArg I.mkQuotient (Rng.add_neg a))

instance instRingQuotientIdeal {R : Type u} [Ring R] (I : Ideal R)
    [I.IsTwoSided] : Ring I.Quotient where
  one := I.mkQuotient 1
  one_mul a := _root_.Quotient.inductionOn a
    (fun a => congrArg I.mkQuotient (Ring.one_mul a))
  mul_one a := _root_.Quotient.inductionOn a
    (fun a => congrArg I.mkQuotient (Ring.mul_one a))

end M402
end
