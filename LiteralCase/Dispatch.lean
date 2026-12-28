module

public import LiteralCase.Equivalence

/-! # Dispatch and binary input families -/

public section

namespace LiteralCase

open Glyph

private theorem stable_full : stable full := by
  intro a b
  cases a <;> cases b <;> simp [full]

theorem policies :
    respects full full ∧ ¬ respects full upper ∧ ¬ respects full simple := by
  refine ⟨(invariance full full).mpr (fun _ _ h => h), ?_, ?_⟩
  · intro h
    have contra := (letter_test full upper (fixed full stable_full)).mp h kelvin
    simp [full, upper] at contra
  · intro h
    have contra := (letter_test full simple (fixed full stable_full)).mp h sharp
    simp [full, simple] at contra

theorem simple_implies_full (x p : List Glyph) :
    hit simple x p → hit full x p := by
  apply implication
  intro c
  cases c <;> rfl

theorem counterexamples :
    (hit upper [dotless] [i] ∧ ¬ hit full [dotless] [i]) ∧
    (hit full [sharp] [s] ∧ ¬ segment full [sharp] [s]) ∧
    (hit simple [capSharp] [sharp] ∧ ¬ hit upper [capSharp] [sharp]) ∧
    (hit full [sharp] [s,s] ∧ ¬ hit simple [sharp] [s,s]) := by
  unfold hit
  refine ⟨by decide, ⟨by decide, ?_⟩, by decide, by decide⟩
  rintro ⟨x,hx,eq⟩
  have hne : x ≠ [] := by
    intro e
    simp [e, full] at eq
  have ex := hx.eq_of_length_le (by simp; exact List.length_pos_iff.mpr hne)
  simp [ex, full] at eq

private theorem unique_prepend (a : Glyph) (ws : List (List Glyph)) (h : ws.Nodup) :
    (ws.map (a :: ·)).Nodup := by
  apply List.pairwise_map.mpr
  exact List.Pairwise.imp (fun hxy he => hxy (List.cons.inj he).2) h

theorem enumeration (a b : Glyph) (hab : a ≠ b) (n : Nat) :
    (words a b n).Nodup ∧ (words a b n).length = 2^n ∧
    ∀ w, w ∈ words a b n ↔ w.length = n ∧ ∀ c ∈ w, c = a ∨ c = b := by
  induction n with
  | zero =>
    refine ⟨by simp [words], by simp [words], ?_⟩
    intro w
    cases w <;> simp [words]
  | succ n ih =>
    refine ⟨?_, ?_, ?_⟩
    · rw [words, List.nodup_append]
      refine ⟨unique_prepend _ _ ih.1, unique_prepend _ _ ih.1, ?_⟩
      simp [hab]
    · simp [words, ih.2.1, Nat.pow_succ, Nat.mul_two]
    · intro w
      cases w with
      | nil => simp [words]
      | cons c xs =>
        simp [words, ih.2.2]
        grind

private theorem repeat_letters (f : Glyph → List Glyph) (a b : Glyph) (h : f a = [b]) (n : Nat) :
    (List.replicate n a).flatMap f = List.replicate n b := by
  induction n with
  | zero => rfl
  | succ n ih => simp [List.replicate_succ, h, ih]

private theorem two_letters (f : Glyph → List Glyph) (a b c : Glyph) (hab : a ≠ b)
    (q : Nat) (ha : f a = [c]) (hb : f b = List.replicate (1 + q) c)
    (x : List Glyph) (hx : ∀ d ∈ x, d = a ∨ d = b) :
    x.flatMap f = List.replicate (x.length + x.count b * q) c := by
  induction x with
  | nil => simp
  | cons d ds ih =>
    have e := ih (fun d' hi => hx d' (by simp [hi]))
    rcases hx d (by simp) with rfl | rfl
    · simp only [List.flatMap_cons, ha, e, List.length_cons, List.count_cons, beq_iff_eq, hab,
        ite_false, Nat.add_zero]
      rw [show ds.length + 1 + ds.count b * q = ds.length + ds.count b * q + 1 by omega,
        List.replicate_succ]
      rfl
    · simp only [List.flatMap_cons, hb, e, List.length_cons, List.count_cons, beq_self_eq_true,
        ite_true, List.replicate_append_replicate, Nat.add_mul, Nat.one_mul]
      congr 1
      omega

private theorem no_second (a b : Glyph) (hab : a ≠ b)
    (x : List Glyph) (hx : ∀ d ∈ x, d = a ∨ d = b) :
    x.count b = 0 ↔ x = List.replicate x.length a := by
  rw [List.count_eq_zero]
  induction x with
  | nil => simp
  | cons d ds ih =>
    have e := ih (fun d' hi => hx d' (by simp [hi]))
    rcases hx d (by simp) with rfl | rfl
    · simp [List.replicate_succ, Ne.symm hab, e]
    · simp [List.replicate_succ, Ne.symm hab]

private theorem kelvin_upper (x : List Glyph) (h : ∀ d ∈ x, d = capK ∨ d = kelvin) :
    x.flatMap upper = x := by
  induction x with
  | nil => rfl
  | cons a xs ih =>
    have e := ih (fun d hd => h d (by simp [hd]))
    rcases h a (by simp) with rfl | rfl <;> simp [upper, e]

theorem kelvin_words (n : Nat) (x : List Glyph) (hx : x ∈ words capK kelvin n) :
    hit (route true false) x (List.replicate n k) ∧
    (hit (route true true) x (List.replicate n k) ↔ x = List.replicate n capK) := by
  obtain ⟨rfl,h⟩ := ((enumeration capK kelvin (by decide) n).2.2 x).mp hx
  constructor
  · change hit simple x _
    rw [hit, repeat_letters simple k k rfl,
      two_letters simple capK kelvin k (by decide) 0 rfl rfl x h]
    simp only [Nat.mul_zero, Nat.add_zero]
    exact List.infix_refl _
  · change hit upper x _ ↔ _
    rw [hit, repeat_letters upper k capK rfl, kelvin_upper x h]
    constructor
    · exact fun hf => (hf.eq_of_length (List.length_replicate)).symm
    · intro e
      exact e ▸ List.infix_refl x

private theorem repeat_infix (a : Glyph) (m n : Nat) :
    List.IsInfix (List.replicate m a) (List.replicate n a) ↔ m ≤ n := by
  constructor
  · intro h
    simpa using h.length_le
  · intro h
    exact ⟨[],List.replicate (n-m) a, by
      simp only [List.nil_append, List.replicate_append_replicate]
      congr 1
      omega⟩

theorem sharp_words (n : Nat) (x : List Glyph) (hx : x ∈ words s sharp n) :
    ¬ hit (route true false) x (List.replicate (n+1) s) ∧
    (hit (route true true) x (List.replicate (n+1) s) ↔ x ≠ List.replicate n s) := by
  obtain ⟨rfl,h⟩ := ((enumeration s sharp (by decide) n).2.2 x).mp hx
  constructor
  · change ¬ hit simple x _
    intro hhit
    have short := List.IsInfix.length_le hhit
    have one : ∀ z : List Glyph, (z.flatMap simple).length = z.length := by
      intro z
      induction z with
      | nil => rfl
      | cons a xs ih => cases a <;> simp [simple, ih]
    simp [one] at short
    omega
  · change hit upper x _ ↔ _
    rw [hit, repeat_letters upper s capS rfl,
      two_letters upper s sharp capS (by decide) 1 rfl rfl x h, repeat_infix, Nat.mul_one, ne_eq,
      ← no_second s sharp (by decide) x h]
    omega

private theorem differs_iff (p x : List Glyph) :
    differs p x ↔ ¬ (hit (route true false) x p ↔ hit (route true true) x p) := by
  simp [differs, hit]

private theorem except_one (a b : Glyph) (hab : a ≠ b) (n : Nat) (p : List Glyph)
    (h : ∀ x ∈ words a b n, differs p x ↔ x ≠ List.replicate n a) :
    (words a b n).countP (differs p) = 2^n - 1 := by
  obtain ⟨nd,len,mem⟩ := enumeration a b hab n
  let z := List.replicate n a
  have hz : z ∈ words a b n := by
    simp [z, mem]
  have unique := nd.count_of_mem hz
  rw [List.count_eq_countP] at unique
  have split := List.length_eq_countP_add_countP (l := words a b n) (· == z)
  rw [unique, len] at split
  have ce : (words a b n).countP (differs p) =
      (words a b n).countP (fun x => ¬(x == z)) := by
    apply List.countP_congr
    intro x hx
    simp only [h x hx, decide_eq_true_eq, beq_iff_eq, z, ne_eq]
  omega

theorem frequency (n : Nat) :
    (words capK kelvin n).countP (differs (List.replicate n k)) = 2^n - 1 ∧
    (words s sharp n).countP (differs (List.replicate (n+1) s)) = 2^n - 1 := by
  constructor
  · apply except_one _ _ (by decide)
    intro x hx
    obtain ⟨yes,flagged⟩ := kelvin_words n x hx
    simp [differs_iff, yes, flagged]
  · apply except_one _ _ (by decide)
    intro x hx
    obtain ⟨no,flagged⟩ := sharp_words n x hx
    simp [differs_iff, no, flagged]

end LiteralCase
