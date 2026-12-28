"""Dispatch examples and the exact probability over complete binary input sets."""

from plot import FAINT, GRID, INK, RUST, TEAL, end, label, line, start


def box(x, y, width, height, color, r=6):
    print(f'<rect x="{x}" y="{y}" width="{width:.2f}" height="{height}" rx="{r}" fill="{color}"/>')


def draw():
    start(910, 352, "One literal pattern, opposing effects of a flag",
          "Kelvin loses a match. Sharp s gains one. The bottom bars show the fraction of "
          "binary inputs affected in either family.")
    label(15, 28, "Effect of re.IGNORECASE on an Arrow string", size=25, weight=700)
    label(15, 55, "Both calls use case=False and regex=False.", size=16, color=FAINT)
    for x, text in ((15, "Input"), (259, "Pattern"), (387, "No flag"), (535, "With flag"), (700, "Full fold")):
        label(x, 94, text, size=17, weight=700)
    line(15, 105, 892, 105)
    for y, name, pattern, a, b in (
        (137, "K   Kelvin (U+212A)", "k", True, False),
        (179, "ß   Sharp s (U+00DF)", "SS", False, True),
    ):
        label(15, y, name, size=17)
        label(259, y, pattern, size=18)
        for x, result in ((387, a), (535, b), (700, True)):
            box(x, y - 22, 107, 30, TEAL if result else RUST)
            label(x + 53, y - 1, "yes" if result else "no", "middle", 17, "white", 700)
    line(15, 203, 892, 203)
    label(15, 239, "Fraction reversed in each binary family", size=20, weight=700)
    for j, n in enumerate((1, 2, 4, 8)):
        d = 2**n
        x = 15 + 221*j
        label(x, 274, f"n = {n}", size=16)
        label(x + 193, 274, f"{d-1} / {d}", anchor="end", size=16, color=RUST, weight=700)
        box(x, 287, 193, 16, GRID, 1)
        box(x, 287, 193*(1-1/d), 16, RUST, 1)
    label(15, 334, "All words of length n have equal weight. The fraction is a model result.", size=16,
          color=FAINT)
    end()


if __name__ == "__main__":
    draw()
