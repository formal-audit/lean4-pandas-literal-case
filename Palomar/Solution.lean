module

public import LiteralCase

/-! # Proofs of the comparison statements -/

public section

open LiteralCase
open LiteralCase.Glyph

namespace LiteralCaseChallenge

theorem indistinguishable {α : Type} (h : α → List α) (x y : List α) :
    (∀ p, hit h x p ↔ hit h y p) ↔ x.flatMap h = y.flatMap h := @LiteralCase.indistinguishable α h x y

theorem invariance {α : Type} (f h : α → List α) :
    respects f h ↔ ∀ x y : List α, x.flatMap f = y.flatMap f → x.flatMap h = y.flatMap h := @LiteralCase.invariance α f h

theorem fixed {α : Type} (f : α → List α) (hs : stable f) (x : List α) :
    (x.flatMap f).flatMap f = x.flatMap f := @LiteralCase.fixed α f hs x

theorem letter_test {α : Type} (f h : α → List α)
    (hf : ∀ x : List α, (x.flatMap f).flatMap f = x.flatMap f) :
    respects f h ↔ ∀ c, (f c).flatMap h = h c := @LiteralCase.letter_test α f h hf

theorem implication {α : Type} (h f : α → List α)
    (hf : ∀ c, (h c).flatMap f = f c) (x p : List α) :
    hit h x p → hit f x p := @LiteralCase.implication α h f hf x p

theorem segment_hit {α : Type} (f : α → List α) (x p : List α) :
    segment f x p → hit f x p := @LiteralCase.segment_hit α f x p

theorem boundaries {α : Type} (f : α → List α) (hs : stable f) (hn : ∀ a, f a ≠ []) :
    (∀ x p, hit f x p ↔ segment f x p) ↔ ∀ a, (f a).length = 1 := @LiteralCase.boundaries α f hs hn

theorem policies :
    respects full full ∧ ¬ respects full upper ∧ ¬ respects full simple := @LiteralCase.policies

theorem simple_implies_full (x p : List Glyph) :
    hit simple x p → hit full x p := @LiteralCase.simple_implies_full x p

theorem counterexamples :
    (hit upper [dotless] [i] ∧ ¬ hit full [dotless] [i]) ∧
    (hit full [sharp] [s] ∧ ¬ segment full [sharp] [s]) ∧
    (hit simple [capSharp] [sharp] ∧ ¬ hit upper [capSharp] [sharp]) ∧
    (hit full [sharp] [s,s] ∧ ¬ hit simple [sharp] [s,s]) := @LiteralCase.counterexamples

theorem enumeration (a b : Glyph) (hab : a ≠ b) (n : Nat) :
    (words a b n).Nodup ∧ (words a b n).length = 2^n ∧
    ∀ w, w ∈ words a b n ↔ w.length = n ∧ ∀ c ∈ w, c = a ∨ c = b := @LiteralCase.enumeration a b hab n

theorem kelvin_words (n : Nat) (x : List Glyph) (hx : x ∈ words capK kelvin n) :
    hit (route true false) x (List.replicate n k) ∧
    (hit (route true true) x (List.replicate n k) ↔ x = List.replicate n capK) := @LiteralCase.kelvin_words n x hx

theorem sharp_words (n : Nat) (x : List Glyph) (hx : x ∈ words s sharp n) :
    ¬ hit (route true false) x (List.replicate (n+1) s) ∧
    (hit (route true true) x (List.replicate (n+1) s) ↔ x ≠ List.replicate n s) := @LiteralCase.sharp_words n x hx

theorem frequency (n : Nat) :
    (words capK kelvin n).countP (differs (List.replicate n k)) = 2^n - 1 ∧
    (words s sharp n).countP (differs (List.replicate (n+1) s)) = 2^n - 1 := @LiteralCase.frequency n

end LiteralCaseChallenge
