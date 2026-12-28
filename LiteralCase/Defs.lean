module

public import Std

/-!
# Literal search after character mappings

A spelling maps a symbol to a finite word. A match may start and end
anywhere in the transformed text. A segment match instead reserves the
endpoints for boundaries in the source text.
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
