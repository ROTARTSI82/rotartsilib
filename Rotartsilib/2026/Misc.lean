module


def em := (P : Type) → P ⊕ (P → Empty)
def peirce := {P : Type} → {Q : Type} → ((P → Q) → P) → P
def not_not_elim := {P : Type} → ((P → Empty) → Empty) → P

noncomputable
def f3 : em → peirce :=
  fun lem P _ x => (lem P).recOn id <| fun h ↦ x (fun p ↦ (h p).elim)

def tactic_f3 : em → peirce := by
  intro lem P Q x
  rcases lem P with hl | hr
  · exact hl
  · have hpq (p : P) : Q := (hr p).elim
    exact x hpq

def f4 : peirce → not_not_elim :=
  fun hp _ hnn => hp (fun h ↦ (hnn h).elim)

def f4_tactic : peirce → not_not_elim := by
  intro hp P hnn
  apply hp (Q := Empty)
  intro h
  exact Empty.elim <| hnn h

def puzzle_1 {a b : Type} : ((a → b) → a) → ((b → a) → b) → a × b :=
  fun f g ↦ ⟨f (fun ia ↦ g (fun _ ↦ ia)), g (fun ib ↦ f fun _ ↦ ib)⟩
