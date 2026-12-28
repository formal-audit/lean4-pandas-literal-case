"""Draw a deterministic SVG directly from numerical data."""

from html import escape

INK = "#15334d"
FAINT = "#577084"
GRID = "#d7e2e8"
TEAL = "#00736f"
RUST = "#b13e16"
GOLD = "#a77300"


def start(w, h, title, description):
    print(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" '
          f'width="{w}" height="{h}" role="img" aria-labelledby="title desc">')
    print(f'<title id="title">{escape(title)}</title><desc id="desc">{escape(description)}</desc>')
    print(f'<rect width="{w}" height="{h}" fill="white"/>')
    print('<g font-family="DejaVu Sans, sans-serif" fill="#15334d">')


def line(x1, y1, x2, y2, color=GRID, thick=1):
    print(f'<path d="M{x1:.2f} {y1:.2f} L{x2:.2f} {y2:.2f}" fill="none" '
          f'stroke="{color}" stroke-width="{thick}" stroke-linecap="round"/>')


def label(x, y, text, anchor="start", size=18, color=INK, weight=400):
    print(f'<text x="{x:.2f}" y="{y:.2f}" text-anchor="{anchor}" font-size="{size}" '
          f'fill="{color}" font-weight="{weight}">{escape(str(text))}</text>')


def point(x, y, color, radius=5):
    print(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{radius}" fill="{color}" '
          'stroke="white" stroke-width="1.5"/>')


def end():
    print("</g></svg>")
