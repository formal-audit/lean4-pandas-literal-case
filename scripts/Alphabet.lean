module

import LiteralCase.Defs
meta import LiteralCase.Defs

/-! Display the finite model as UTF-8 for comparison to character data. -/

open LiteralCase LiteralCase.Glyph

private def symbol : Glyph → Char
  | capK => 'K'
  | k => 'k'
  | kelvin => 'K'
  | capS => 'S'
  | s => 's'
  | sharp => 'ß'
  | capSharp => 'ẞ'
  | capI => 'I'
  | i => 'i'
  | dotless => 'ı'

private def spelling (f : Glyph → List Glyph) (c : Glyph) : String :=
  String.ofList ((f c).map symbol)

#eval show IO Unit from do
  for c in [capK, k, kelvin, capS, s, sharp, capSharp, capI, i, dotless] do
    IO.println s!"{symbol c} {spelling upper c} {spelling simple c} {spelling full c}"
