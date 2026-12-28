module

public import LiteralCase.Defs

/-! # Character tests for invariance and for source boundaries -/

public section

namespace LiteralCase

theorem indistinguishable {α : Type} (h : α → List α) (x y : List α) :
    (∀ p, hit h x p ↔ hit h y p) ↔ x.flatMap h = y.flatMap h := by
  constructor
  · intro cong
    have hxy := (cong x).mp (List.infix_refl _)
    have hyx := (cong y).mpr (List.infix_refl _)
    exact List.IsInfix.eq_of_length_le hxy (List.IsInfix.length_le hyx)
  · intro he p
    simp [hit, he]

theorem invariance {α : Type} (f h : α → List α) :
    respects f h ↔ ∀ x y : List α, x.flatMap f = y.flatMap f → x.flatMap h = y.flatMap h := by
  constructor
  · intro hrs x y hxy
    apply (indistinguishable h x y).mp
    exact fun p => hrs x y p p hxy rfl
  · intro hxy x y p q hx hp
    simp [hit, hxy x y hx, hxy p q hp]


private theorem fixed_letters {α : Type} (f : α → List α) (xs : List α)
    (h : ∀ c ∈ xs, f c = [c]) : xs.flatMap f = xs := by
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    simp [h a (by simp), ih (fun c hc => h c (by simp [hc]))]

private theorem compose {α : Type} (f h : α → List α)
    (hc : ∀ c, (f c).flatMap h = h c) (x : List α) :
    (x.flatMap f).flatMap h = x.flatMap h := by
  simp only [List.flatMap_assoc, hc]

theorem fixed {α : Type} (f : α → List α) (hs : stable f) (x : List α) :
    (x.flatMap f).flatMap f = x.flatMap f := by
  apply compose _ _ _ x
  intro c
  exact fixed_letters f _ (hs c)

theorem letter_test {α : Type} (f h : α → List α)
    (hf : ∀ x : List α, (x.flatMap f).flatMap f = x.flatMap f) :
    respects f h ↔ ∀ c, (f c).flatMap h = h c := by
  rw [invariance]
  constructor
  · intro hxy c
    have v := hxy ([c].flatMap f) [c] (hf [c])
    simpa using v
  · intro hc x y eq
    rw [← compose f h hc x, ← compose f h hc y, eq]

private theorem map_infix {α : Type} (f : α → List α) {x p : List α}
    (h : List.IsInfix p x) : hit f x p := by
  obtain ⟨u,v,rfl⟩ := h
  exact ⟨u.flatMap f, v.flatMap f, by simp⟩

theorem implication {α : Type} (h f : α → List α)
    (hf : ∀ c, (h c).flatMap f = f c) (x p : List α) :
    hit h x p → hit f x p := by
  intro hhit
  have both := map_infix f hhit
  simpa only [hit, compose h f hf] using both

theorem segment_hit {α : Type} (f : α → List α) (x p : List α) :
    segment f x p → hit f x p := by
  rintro ⟨y,hy,hp⟩
  unfold hit
  rw [← hp]
  exact map_infix f hy

private theorem singleton_segment {α : Type} (f : α → List α) (a b : α)
    (hs : segment f [a] [b]) (hb : f b = [b]) : f a = [b] := by
  obtain ⟨y,hy,he⟩ := hs
  have hne : y ≠ [] := by
    intro h
    simp [h, hb] at he
  have ey := hy.eq_of_length_le (by simp; exact List.length_pos_iff.mpr hne)
  simpa [ey, hb] using he

private theorem pointwise {α : Type} (f : α → List α) (g : α → α)
    (h : ∀ a, f a = [g a]) (x : List α) : x.flatMap f = x.map g := by
  induction x <;> simp_all

theorem boundaries {α : Type} (f : α → List α) (hs : stable f) (hn : ∀ a, f a ≠ []) :
    (∀ x p, hit f x p ↔ segment f x p) ↔ ∀ a, (f a).length = 1 := by
  constructor
  · intro all a
    cases e : f a with
    | nil => exact (hn a e).elim
    | cons b bs =>
      have hb := hs a b (by simp [e])
      have hh : hit f [a] [b] := by
        simp only [hit, List.flatMap_singleton, e, hb]
        exact ⟨[],bs,rfl⟩
      rw [← e, singleton_segment f a b ((all [a] [b]).mp hh) hb]
      rfl
  · intro h x p
    have h1 : ∀ a, ∃ b, f a = [b] := fun a => List.length_eq_one_iff.mp (h a)
    let g a := Classical.choose (h1 a)
    have point := pointwise f g fun a => Classical.choose_spec (h1 a)
    refine ⟨?_, segment_hit f x p⟩
    rintro ⟨u,v,hx⟩
    rw [point x] at hx
    obtain ⟨uv,w,rfl,hleft,_⟩ := List.map_eq_append_iff.mp hx.symm
    obtain ⟨r,s,rfl,_,hs⟩ := List.map_eq_append_iff.mp hleft
    exact ⟨s, ⟨r,w,rfl⟩, (point s).trans hs⟩

end LiteralCase
