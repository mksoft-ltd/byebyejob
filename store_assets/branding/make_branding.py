#!/usr/bin/env python3
"""Generate every ByeByeJob brand SVG from one set of constants.

Run this, then `render.sh`, then `dart run flutter_launcher_icons` from the
project root. Edit the constants here — never the emitted SVG, it is
overwritten on every run.

The mark is "the floor": a shield split by a step. See store_assets/BRAND.md.
Two of the sizings below are *computed*, not chosen, because the mark has its
farthest-from-centre detail at the shield's top corners rather than anywhere a
rule of thumb would look. `coverage_for_round_mask` does that arithmetic and
the script prints its inputs, so a geometry change immediately shows whether
something has been pushed outside a launcher mask.
"""

from pathlib import Path

OUT = Path(__file__).parent

# --- Palette ---------------------------------------------------------------
# Taken from lib/core/constants/app_colors.dart. These are the same numbers,
# not a parallel set; if one moves the other has to move with it.
NAVY = "#1E3A5F"        # AppColors.primary      — plate, shield on light
NAVY_DEEP = "#0D2137"   # AppColors.primaryDark  — the far corner of the plate
TEAL = "#00897B"        # AppColors.accent       — the floor, the shield's foot
TEAL_LIGHT = "#4DB6AC"  # AppColors.accentLight  — accents on dark ground
PAPER = "#F5F7FA"       # AppColors.background   — the shield's upper field
MUTED = "#A8BDD4"       # store creative only: subheads on the navy plate

# --- The mark, in its own 1024-unit design space ---------------------------
# Everything below is expressed against this square and then scaled into
# whichever canvas an asset needs, so there is exactly one geometry.
DESIGN = 1024.0

SHIELD_W = 572.0        # width across the shoulders
SHIELD_TOP = 206.0
SHIELD_BOTTOM = 838.0   # the tip
SHIELD_CORNER = 104.0   # radius of the two top corners
SHOULDER = 0.48         # fraction of the height where the taper to the tip starts

# The step that splits the shield. Teal below, paper above. The boundary sits
# lower on the left and steps up on the right: the floor is flat and known, and
# knowing it is what raises you. Both y values are absolute in design space.
STEP_Y_LEFT = 590.0
STEP_Y_RIGHT = 500.0
STEP_X = 512.0          # where the riser sits
STEP_R = 26.0           # rounding on the two step corners
STEP_GAP = 14.0         # plate-coloured gap along the boundary (total width)

CX = DESIGN / 2


def shield_path() -> str:
    """The shield outline: flat top with rounded corners, tapering to a tip."""
    half = SHIELD_W / 2
    left, right = CX - half, CX + half
    top, bottom = SHIELD_TOP, SHIELD_BOTTOM
    height = bottom - top
    shoulder = top + SHOULDER * height
    drop = bottom - shoulder
    r = SHIELD_CORNER
    return (
        f"M {left + r:.1f},{top:.1f} "
        f"H {right - r:.1f} "
        f"A {r:.1f},{r:.1f} 0 0 1 {right:.1f},{top + r:.1f} "
        f"V {shoulder:.1f} "
        f"C {right:.1f},{shoulder + 0.42 * drop:.1f} "
        f"{CX + 0.62 * half:.1f},{bottom - 0.10 * drop:.1f} "
        f"{CX:.1f},{bottom:.1f} "
        f"C {CX - 0.62 * half:.1f},{bottom - 0.10 * drop:.1f} "
        f"{left:.1f},{shoulder + 0.42 * drop:.1f} "
        f"{left:.1f},{shoulder:.1f} "
        f"V {top + r:.1f} "
        f"A {r:.1f},{r:.1f} 0 0 1 {left + r:.1f},{top:.1f} Z"
    )


def _boundary(offset: float) -> str:
    """The step boundary as an open path, running well past both shield edges.

    Drawn wide and then clipped to the shield, so the step never has to know
    where the shield's sides are.
    """
    y_l = STEP_Y_LEFT + offset
    y_r = STEP_Y_RIGHT + offset
    r = STEP_R
    return (
        f"M -80,{y_l:.1f} "
        f"H {STEP_X - r:.1f} "
        f"Q {STEP_X:.1f},{y_l:.1f} {STEP_X:.1f},{y_l - r:.1f} "
        f"V {y_r + r:.1f} "
        f"Q {STEP_X:.1f},{y_r:.1f} {STEP_X + r:.1f},{y_r:.1f} "
        f"H {DESIGN + 80:.1f}"
    )


def upper_path() -> str:
    """Everything above the boundary — the paper field."""
    return _boundary(-STEP_GAP / 2) + f" V -80 H -80 Z"


def lower_path() -> str:
    """Everything below the boundary — the teal foot."""
    return _boundary(STEP_GAP / 2) + f" V {DESIGN + 80:.0f} H -80 Z"


def mark(uid: str, upper: str, lower: str) -> str:
    """The mark itself, in design space. `uid` keeps clip ids unique per file."""
    return f"""  <defs>
    <clipPath id="shield-{uid}">
      <path d="{shield_path()}" />
    </clipPath>
  </defs>
  <g clip-path="url(#shield-{uid})">
    <path d="{upper_path()}" fill="{upper}" />
    <path d="{lower_path()}" fill="{lower}" />
  </g>"""


def bbox():
    """(width, height, centre_x, centre_y) of the mark's bounding box."""
    w = SHIELD_W
    h = SHIELD_BOTTOM - SHIELD_TOP
    return w, h, CX, SHIELD_TOP + h / 2


def max_radius() -> float:
    """Distance from the mark's centre to the farthest point actually drawn.

    That is a top corner, not the tip and not a bounding-box corner — the
    shield is wider at the top than it is deep below its own centre. Getting
    this wrong is how a launcher mask ends up shaving the shoulders off.
    """
    _, _, cx, cy = bbox()
    corner = ((cx + SHIELD_W / 2 - CX) ** 2 + (cy - SHIELD_TOP) ** 2) ** 0.5
    tip = SHIELD_BOTTOM - cy
    return max(corner, tip)


def coverage_for_round_mask(visible_fraction: float) -> float:
    """What fraction of a canvas the mark's span may occupy under a round mask.

    Draw the mark at span = coverage * canvas and its farthest point lands
    exactly on the safe circle. Derived rather than eyeballed because
    span/max_radius is 1.5 for this mark, not the ~2 a circular mark would give.
    """
    _, h, _, _ = bbox()
    return visible_fraction / 2 * h / max_radius()


def svg(w: float, h: float, body: str, extra_defs: str = "") -> str:
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w:.0f}" '
        f'height="{h:.0f}" viewBox="0 0 {w:.0f} {h:.0f}">\n'
        f"{extra_defs}{body}\n</svg>\n"
    )


PLATE_GRADIENT = f"""  <defs>
    <linearGradient id="plate" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="{NAVY}" />
      <stop offset="1" stop-color="{NAVY_DEEP}" />
    </linearGradient>
  </defs>
"""


def scaled(inner: str, scale: float, canvas: float) -> str:
    """Place design-space content, scaled about the mark's centre, on `canvas`."""
    _, _, cx, cy = bbox()
    tx = canvas / 2 - cx * scale
    ty = canvas / 2 - cy * scale
    return f'  <g transform="translate({tx:.2f},{ty:.2f}) scale({scale:.4f})">\n{inner}\n  </g>'


# --- Assets ----------------------------------------------------------------

def icon_master() -> str:
    """1024² opaque app icon: iOS and the legacy Android mipmaps.

    Full-bleed square. iOS applies its own superellipse mask and Android's
    legacy mipmaps are square, so no corner rounding is baked in here.
    """
    body = (
        f'  <rect width="{DESIGN:.0f}" height="{DESIGN:.0f}" fill="url(#plate)" />\n'
        + mark("m", PAPER, TEAL)
    )
    return svg(DESIGN, DESIGN, body, PLATE_GRADIENT)


def icon_foreground(scale: float) -> str:
    """1024² transparent Android adaptive foreground.

    flutter_launcher_icons insets this by 16%, so the source canvas lands on
    68% of the 108 dp layer; `scale` comes from coverage_for_round_mask.
    """
    return svg(DESIGN, DESIGN, scaled(mark("f", PAPER, TEAL), scale, DESIGN))


def splash_logo(scale: float) -> str:
    """768² transparent launch-screen logo, for the *light* launch background.

    The paper field would vanish on #F5F7FA, so on light ground the shield
    inverts: navy above the step, teal below, with the gap left transparent so
    the launch background itself shows through it.
    """
    canvas = 768.0
    return svg(canvas, canvas, scaled(mark("s", NAVY, TEAL), scale * canvas / DESIGN, canvas))


# Play crops the feature graphic on some surfaces, so everything that carries
# meaning is kept inside this margin on both sides. An earlier layout had the
# mark starting at x=63 and the longest line finishing near x=1010; both would
# survive the uncropped 1024x500 and lose an edge everywhere else.
FEATURE_SAFE = 100.0


def feature_graphic() -> str:
    """1024x500 Google Play feature graphic."""
    w, h = 1024.0, 500.0
    _, mh, cx, cy = bbox()
    # The mark, sized so its left edge clears FEATURE_SAFE with room to spare.
    s = 290.0 / mh
    mark_cx = 252.0
    mx, my = mark_cx - cx * s, h / 2 - cy * s
    text_x = 432.0
    font = "-apple-system, BlinkMacSystemFont, 'Helvetica Neue', Helvetica, Arial, sans-serif"
    body = f"""  <rect width="{w:.0f}" height="{h:.0f}" fill="url(#plate)" />
  <circle cx="880" cy="60" r="300" fill="{TEAL}" fill-opacity="0.10" />
  <circle cx="90" cy="470" r="230" fill="{TEAL_LIGHT}" fill-opacity="0.07" />
  <g transform="translate({mx:.2f},{my:.2f}) scale({s:.4f})">
{mark("g", PAPER, TEAL)}
  </g>
  <text x="{text_x:.0f}" y="216" font-family="{font}" font-size="76" font-weight="700"
        letter-spacing="-1.6" fill="{PAPER}">ByeByeJob</text>
  <text x="{text_x:.0f}" y="284" font-family="{font}" font-size="33" font-weight="600"
        fill="{TEAL_LIGHT}">Redundancy &amp; severance pay</text>
  <text x="{text_x:.0f}" y="336" font-family="{font}" font-size="29" font-weight="500"
        fill="{MUTED}">Work out what you are owed</text>
  <text x="{text_x:.0f}" y="384" font-family="{font}" font-size="26" font-weight="500"
        fill="{MUTED}" fill-opacity="0.85">UK and US · Free calculator · No ads</text>"""
    return svg(w, h, body, PLATE_GRADIENT)


def main() -> None:
    w, h, _, _ = bbox()
    mr = max_radius()

    # Adaptive foreground: the source canvas maps to 68% of the 108 dp layer,
    # and the mask-safe circle is 66 dp of that layer.
    adaptive_visible = (66.0 / 108.0) / 0.68
    adaptive = coverage_for_round_mask(adaptive_visible)
    # Placing the mark at span = adaptive * DESIGN means scaling design space by:
    adaptive_scale = adaptive * DESIGN / h

    # Android 12+ splash icon is masked to a circle over the middle two thirds
    # of its canvas, with no inset applied by anything.
    splash = coverage_for_round_mask(2.0 / 3.0)
    splash_scale = splash * DESIGN / h

    (OUT / "icon_master.svg").write_text(icon_master())
    (OUT / "icon_foreground.svg").write_text(icon_foreground(adaptive_scale))
    (OUT / "splash_logo.svg").write_text(splash_logo(splash_scale))
    (OUT / "feature_graphic.svg").write_text(feature_graphic())

    print(f"mark bbox            {w:.0f} x {h:.0f} in a {DESIGN:.0f} design space")
    print(f"max radius           {mr:.1f}  (a top corner, not the tip)")
    print(f"span / max radius    {h / mr:.3f}")
    print(f"adaptive coverage    {adaptive:.4f}  -> scale {adaptive_scale:.4f}")
    print(f"splash coverage      {splash:.4f}  -> scale {splash_scale:.4f}")
    print("wrote icon_master.svg icon_foreground.svg splash_logo.svg feature_graphic.svg")


if __name__ == "__main__":
    main()
