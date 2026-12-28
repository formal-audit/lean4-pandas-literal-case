module

public import Std

/-!
# A redundant flag can reverse a literal search in pandas

A hit uses the transformed text, whereas a segment begins and ends at a source
character boundary. The upper, simple and full functions restrict character
mappings to a closed alphabet. The dispatch switches denote Arrow storage and
nonzero regex flags. The pattern itself is literal throughout.
-/

@[expose] public section

namespace LiteralCase

def hit {α : Type} (h : α → List α) (x p : List α) : Prop :=
  List.IsInfix (p.flatMap h) (x.flatMap h)

def segment {α : Type} (h : α → List α) (x p : List α) : Prop :=
  ∃ y, List.IsInfix y x ∧ y.flatMap h = p.flatMap h

def stable {α : Type} (f : α → List α) : Prop :=
  ∀ a b, b ∈ f a → f b = [b]

def respects {α : Type} (f h : α → List α) : Prop :=
  ∀ x y p q, x.flatMap f = y.flatMap f → p.flatMap f = q.flatMap f →
    (hit h x p ↔ hit h y q)

/-- Symbols from the Unicode mappings used in the experiments. -/
inductive Glyph where
  | capK | k | kelvin | capS | s | sharp | capSharp | capI | i | dotless
  deriving DecidableEq

open Glyph

/-- Unconditional uppercase. -/
def upper : Glyph → List Glyph
  | k => [capK]
  | s => [capS]
  | sharp => [capS, capS]
  | i | dotless => [capI]
  | a => [a]

/-- Default simple folding. -/
def simple : Glyph → List Glyph
  | capK | kelvin => [k]
  | capS => [s]
  | capSharp => [sharp]
  | capI => [i]
  | a => [a]

/-- Default full folding. -/
def full : Glyph → List Glyph
  | capK | kelvin => [k]
  | capS => [s]
  | sharp | capSharp => [s, s]
  | capI => [i]
  | a => [a]

/-- Case-insensitive literal dispatch. The last switch records nonzero flags. -/
def route (arrow flags : Bool) : Glyph → List Glyph :=
  if arrow && !flags then simple else upper

def differs (p x : List Glyph) : Bool :=
  decide (¬ (List.IsInfix (p.flatMap (route true false)) (x.flatMap (route true false)) ↔
    List.IsInfix (p.flatMap (route true true)) (x.flatMap (route true true))))

def words (a b : Glyph) : Nat → List (List Glyph)
  | 0 => [[]]
  | n + 1 => (words a b n).map (a :: ·) ++ (words a b n).map (b :: ·)

end LiteralCase

open LiteralCase
open LiteralCase.Glyph

namespace LiteralCaseChallenge

theorem indistinguishable {α : Type} (h : α → List α) (x y : List α) :
    (∀ p, hit h x p ↔ hit h y p) ↔ x.flatMap h = y.flatMap h := by
  sorry

theorem invariance {α : Type} (f h : α → List α) :
    respects f h ↔ ∀ x y : List α, x.flatMap f = y.flatMap f → x.flatMap h = y.flatMap h := by
  sorry

theorem fixed {α : Type} (f : α → List α) (hs : stable f) (x : List α) :
    (x.flatMap f).flatMap f = x.flatMap f := by
  sorry

theorem letter_test {α : Type} (f h : α → List α)
    (hf : ∀ x : List α, (x.flatMap f).flatMap f = x.flatMap f) :
    respects f h ↔ ∀ c, (f c).flatMap h = h c := by
  sorry

theorem implication {α : Type} (h f : α → List α)
    (hf : ∀ c, (h c).flatMap f = f c) (x p : List α) :
    hit h x p → hit f x p := by
  sorry

theorem segment_hit {α : Type} (f : α → List α) (x p : List α) :
    segment f x p → hit f x p := by
  sorry

theorem boundaries {α : Type} (f : α → List α) (hs : stable f) (hn : ∀ a, f a ≠ []) :
    (∀ x p, hit f x p ↔ segment f x p) ↔ ∀ a, (f a).length = 1 := by
  sorry

theorem policies :
    respects full full ∧ ¬ respects full upper ∧ ¬ respects full simple := by
  sorry

theorem simple_implies_full (x p : List Glyph) :
    hit simple x p → hit full x p := by
  sorry

theorem counterexamples :
    (hit upper [dotless] [i] ∧ ¬ hit full [dotless] [i]) ∧
    (hit full [sharp] [s] ∧ ¬ segment full [sharp] [s]) ∧
    (hit simple [capSharp] [sharp] ∧ ¬ hit upper [capSharp] [sharp]) ∧
    (hit full [sharp] [s,s] ∧ ¬ hit simple [sharp] [s,s]) := by
  sorry

theorem enumeration (a b : Glyph) (hab : a ≠ b) (n : Nat) :
    (words a b n).Nodup ∧ (words a b n).length = 2^n ∧
    ∀ w, w ∈ words a b n ↔ w.length = n ∧ ∀ c ∈ w, c = a ∨ c = b := by
  sorry

theorem kelvin_words (n : Nat) (x : List Glyph) (hx : x ∈ words capK kelvin n) :
    hit (route true false) x (List.replicate n k) ∧
    (hit (route true true) x (List.replicate n k) ↔ x = List.replicate n capK) := by
  sorry

theorem sharp_words (n : Nat) (x : List Glyph) (hx : x ∈ words s sharp n) :
    ¬ hit (route true false) x (List.replicate (n+1) s) ∧
    (hit (route true true) x (List.replicate (n+1) s) ↔ x ≠ List.replicate n s) := by
  sorry

theorem frequency (n : Nat) :
    (words capK kelvin n).countP (differs (List.replicate n k)) = 2^n - 1 ∧
    (words s sharp n).countP (differs (List.replicate (n+1) s)) = 2^n - 1 := by
  sorry

end LiteralCaseChallenge
