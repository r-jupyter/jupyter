"""The hex stickers of the r-jupyter features, on the frame of hera's."""
import math, os, sys
W, H = 520, 600
TEAL, TEAL2, DEEP, MINT = "#1f9a72", "#2a9d8f", "#0f5c4a", "#7fd6a4"
GOLD, GOLD2, BLUE, NAVY, ORANGE, SKY = "#d9b23a", "#b8901c", "#2f73c8", "#0b1630", "#F37726", "#6fa8ec"

def hexpts(s, cx=260, cy=300):
    pts = [(260, 0), (520, 150), (520, 450), (260, 600), (0, 450), (0, 150)]
    return " ".join(f"{cx+(x-cx)*s:.1f},{cy+(y-cy)*s:.1f}" for x, y in pts)

def eye(x, y, deg=0, s=1.0, rim=GOLD2, leaf=TEAL, ring=GOLD, iris=BLUE, pupil=NAVY, inner="", opacity=1):
    return (f'<g transform="translate({x:.1f},{y:.1f}) rotate({deg:.1f}) scale({s})" opacity="{opacity}">'
            f'<ellipse rx="21" ry="26" fill="{rim}"/><ellipse cy="2" rx="18" ry="22" fill="{leaf}"/>'
            f'<ellipse cy="3" rx="12.5" ry="15.5" fill="{ring}"/><ellipse cy="4" rx="11" ry="13.5" fill="{iris}"/>'
            f'<ellipse cy="5.5" rx="6" ry="7.5" fill="{pupil}"/>{inner}</g>')

def ghost(x, y, deg, s):
    return (f'<g transform="translate({x:.1f},{y:.1f}) rotate({deg:.1f}) scale({s})" fill="none" stroke="{MINT}" opacity="0.45">'
            f'<ellipse rx="19" ry="24" stroke-width="3"/><ellipse cy="4" rx="9" ry="11" stroke-width="2.5"/></g>')

def line(x1, y1, x2, y2, stroke=MINT, width=1, opacity=1):
    return (f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{stroke}" '
            f'stroke-width="{width}" stroke-linecap="round" opacity="{opacity}"/>')

def rect(x, y, w, h, r, fill, extra=""):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" {extra}/>'

def vane(length, width, start=0.12):
    """The barbs of a feather that grows up from the origin."""
    out = [f'<path d="M0,{-length*start:.1f} C{width*0.7:.1f},{-length*0.3:.1f} {width:.1f},{-length*0.7:.1f} {width*0.62:.1f},{-length:.1f} '
           f'L{-width*0.62:.1f},{-length:.1f} C{-width:.1f},{-length*0.7:.1f} {-width*0.7:.1f},{-length*0.3:.1f} 0,{-length*start:.1f} Z" fill="url(#vane)"/>']
    n = 13
    for i in range(1, n):
        y = -length * (start + (0.94 - start) * i / n)
        w = width * 0.8 * math.sin(math.pi * (0.12 + 0.62 * i / n))
        for side in (-1, 1):
            out.append(line(0, y, side * w, y - w * 0.55, MINT, 2, 0.45))
    return "".join(out)

def feather(x, y, deg, length, s, width=46, **k):
    return (f'<g transform="translate({x},{y}) rotate({deg})">' + vane(length, width) +
            line(0, 0, 0, -length, GOLD, 5) + eye(0, -length, 0, s, **k) + "</g>")

def polar(cx, cy, r, deg):
    a = math.radians(deg)
    return cx + r * math.sin(a), cy - r * math.cos(a)

def jupyter():
    """Every feature together: feathers around a centre."""
    out = []
    for d in range(0, 360, 60):
        out.append(f'<g transform="translate(260,238) rotate({d})">{vane(118, 50, 0)}</g>')
    for d in range(0, 360, 60):
        x, y = polar(260, 238, 118, d); out.append(eye(x, y, d, 2.15))
    return "".join(out) + f'<circle cx="260" cy="238" r="27" fill="{ORANGE}"/>'

def display():
    """A table of eyes, under its header."""
    out = [rect(112, 122, 296, 278, 18, DEEP, f'stroke="{TEAL2}" stroke-width="7"'),
           f'<path d="M112,170 V140 a18,18 0 0 1 18,-18 H390 a18,18 0 0 1 18,18 V170 Z" fill="{GOLD}"/>']
    for x in (211, 309): out.append(line(x, 174, x, 396, TEAL2, 5))
    out.append(line(116, 285, 404, 285, TEAL2, 5))
    for y in (227, 341):
        for x in (161, 260, 359): out.append(eye(x, y, 0, 1.8))
    return "".join(out)

def errors():
    """A feather that broke."""
    low = (f'<g transform="translate(214,402) rotate(-6)">{vane(190, 58)}{line(0, 0, 0, -196, GOLD, 8)}</g>')
    top = (f'<g transform="translate(192,210) rotate(68)">{vane(150, 62, 0)}{line(0, 6, 0, -150, GOLD, 8)}'
           + eye(0, -150, 0, 2.9, rim="#a83a12", leaf=ORANGE, ring="#ffd9a8", iris="#c8321e", pupil=NAVY) + "</g>")
    sparks = "".join(line(*polar(186, 200, 34, d), *polar(186, 200, 68, d), "#ffd9a8", 8) for d in (-75, -42, -9))
    return low + top + sparks

def notifications():
    """A bell, whose dome is a fan."""
    bell = ("M260,84 C182,84 158,146 158,214 C158,282 140,306 118,334 L402,334 C380,306 362,282 362,214 C362,146 338,84 260,84 Z")
    out = [f'<circle cx="260" cy="82" r="17" fill="{GOLD}"/><circle cx="260" cy="356" r="31" fill="{GOLD}"/>',
           f'<clipPath id="bell"><path d="{bell}"/></clipPath><path d="{bell}" fill="url(#vane)"/><g clip-path="url(#bell)">']
    for d in range(-66, 67, 11): out.append(line(260, 350, *polar(260, 350, 330, d), MINT, 2.5, 0.45))
    out.append("</g>" + rect(106, 322, 308, 26, 13, GOLD) + eye(260, 212, 0, 3.3))
    out.append(f'<circle cx="352" cy="142" r="37" fill="{NAVY}"/><circle cx="352" cy="142" r="27" fill="{ORANGE}"/>')
    return "".join(out)

def statusbar():
    """A window, and what shows at its bottom."""
    out = [rect(100, 128, 320, 270, 20, "#13233f", f'stroke="{TEAL2}" stroke-width="8"')]
    for i, w in enumerate((190, 120, 220)): out.append(line(134, 168 + 38 * i, 134 + w, 168 + 38 * i, SKY, 13, 0.4))
    out.append(f'<path d="M100,292 H420 V378 a20,20 0 0 1 -20,20 H120 a20,20 0 0 1 -20,-20 Z" fill="{TEAL}"/>')
    out.append(eye(156, 345, 90, 1.7, leaf=DEEP)); out.append(line(222, 345, 304, 345, "#d5f3e4", 15))
    out.append(eye(368, 345, 90, 1.7, leaf=DEEP, rim=ORANGE, ring=ORANGE))
    return "".join(out)

def progress():
    """A fan that opens as the code runs."""
    cx, cy, out = 260, 356, []
    x0, y0 = polar(cx, cy, 214, -90); x1, y1 = polar(cx, cy, 214, 30)
    degs = list(range(-75, 76, 30))
    out.append(f'<path d="M{cx},{cy} L{x0:.1f},{y0:.1f} A214,214 0 0 1 {x1:.1f},{y1:.1f} Z" fill="url(#vane)"/>')
    for d in range(-86, 30, 6): out.append(line(cx, cy, *polar(cx, cy, 208, d), MINT, 2, 0.4))
    for i, d in enumerate(degs):
        x, y = polar(cx, cy, 170, d)
        if i < 4: out.append(eye(x, y, d, 1.8))
        else: out.append(line(*polar(cx, cy, 40, d), *polar(cx, cy, 126, d), MINT, 4, 0.4) + ghost(x, y, d, 1.8))
    return "".join(out) + f'<circle cx="{cx}" cy="{cy}" r="30" fill="{ORANGE}"/>'

def htmlwidgets():
    """An eye between angle brackets: HTML that looks back."""
    s = f'fill="none" stroke="{GOLD}" stroke-width="30" stroke-linecap="round" stroke-linejoin="round"'
    return f'<path d="M142,142 L62,240 L142,338" {s}/><path d="M378,142 L458,240 L378,338" {s}/>' + eye(260, 236, 0, 4.7)

def widgets():
    """Sliders, with eyes to hold them."""
    out = []
    for y, x in ((132, 330), (236, 186), (340, 292)):
        out += [line(92, y, 428, y, DEEP, 24), line(92, y, x, y, TEAL2, 24), eye(x, y, 0, 1.95)]
    return "".join(out)

def conflicted():
    """Two feathers with the same place."""
    return (feather(140, 404, 36, 320, 2.7, 52) +
            feather(380, 404, -36, 320, 2.7, 52, rim="#a83a12", leaf=ORANGE, ring="#ffd9a8"))

def variables():
    """A variable, opened on those it contains."""
    out = [f'<path d="M166,190 V344 a18,18 0 0 0 18,18 H222 M166,244 a18,18 0 0 0 18,18 H222" fill="none" stroke="{GOLD}" stroke-width="10"/>',
           eye(166, 156, 0, 2.6), line(252, 156, 400, 156, "#d5f3e4", 19)]
    for y, x, k in ((262, 424, {}), (362, 386, dict(rim="#a83a12", leaf=ORANGE, ring="#ffd9a8"))):
        out += [eye(248, y, 0, 1.8, **k), line(312, y, x, y, SKY, 17, 0.55)]
    return "".join(out)

def play(x, y, r, corner, fill):
    """A play button: a triangle that points right, with round corners."""
    r -= corner
    pts = " ".join("%.1f,%.1f" % (x + r * math.cos(math.radians(d)), y + r * math.sin(math.radians(d))) for d in (0, 120, 240))
    return f'<polygon points="{pts}" fill="{fill}" stroke="{fill}" stroke-width="{2 * corner}" stroke-linejoin="round"/>'

def run():
    """An eye to click: it has the shape of a play button."""
    rings = ((152, 44, GOLD2), (132, 38, TEAL), (96, 28, GOLD), (84, 25, BLUE), (48, 14, NAVY))
    return "".join(play(240, 238, r, c, fill) for r, c, fill in rings)

def completion():
    """Half an eye is typed: after the cursor, the rest is suggested."""
    x, y, s = 260, 236, 5
    out = [f'<clipPath id="typed"><rect width="{x - 16}" height="{H}"/></clipPath><g clip-path="url(#typed)">{eye(x, y, 0, s)}</g>',
           f'<g fill="none" stroke="{MINT}" stroke-width="10" opacity="0.6">']
    for cy, rx, ry, dash in ((0, 20, 25, ' stroke-dasharray="21 17"'), (3, 12, 15, ""), (5.5, 6, 7.5, "")):
        t = math.asin(16 / (rx * s))
        x0, dy = x + 16, ry * s * math.cos(t)
        out.append(f'<path d="M{x0},{y + cy * s - dy:.1f} A{rx * s:g},{ry * s:g} 0 0 1 {x0},{y + cy * s + dy:.1f}"{dash}/>')
    out.append(f'</g><path d="M236,88 Q260,88 260,108 V366 Q260,386 236,386 M284,88 Q260,88 260,108 M284,386 Q260,386 260,366" '
               f'fill="none" stroke="{ORANGE}" stroke-width="14" stroke-linecap="round"/>')
    return "".join(out)

FEATURES = [jupyter, display, errors, notifications, statusbar, progress, htmlwidgets, widgets, conflicted, variables, run, completion]

def outline(text, size, x, y, fill, gap):
    """A text as outlines: its width, and its path."""
    from fontTools.ttLib import TTFont
    from fontTools.pens.svgPathPen import SVGPathPen
    from fontTools.pens.transformPen import TransformPen
    font = TTFont(os.path.join(os.environ["CONDA_PREFIX"], "fonts", "Ubuntu-M.ttf"))
    gs, cmap, upm = font.getGlyphSet(), font.getBestCmap(), font["head"].unitsPerEm
    s, start, pen = size / upm, x, SVGPathPen(gs, ntos=lambda v: f"{v:.1f}")
    for c in text:
        gs[cmap[ord(c)]].draw(TransformPen(pen, (s, 0, 0, -s, x, y)))
        x += gs[cmap[ord(c)]].width * s + gap
    return x - gap - start, f'<path d="{pen.getCommands()}" fill="{fill}"/>'

def name_path(text):
    """The name of the package: a feature's has a small "jupyter." in front."""
    prefix = "" if text == "jupyter" else "jupyter."
    def draw(size, x=0):
        before, small = outline(prefix, size / 2, x, 474, "#5fae93", 1) if prefix else (-3, "")
        width, name = outline(text, size, x + before + 3, 474, "#ffffff", 2)
        return before + 3 + width, small + name
    size = next(z for z in range(66, 0, -1) if draw(z)[0] <= 335)
    return draw(size, 260 - draw(size)[0] / 2)[1]

def sticker(f):
    n = f.__name__
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">
  <title>{n}</title>
  <defs>
    <clipPath id="inner"><polygon points="{hexpts(0.935)}"/></clipPath>
    <linearGradient id="bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#17294a"/><stop offset="1" stop-color="#0a1326"/></linearGradient>
    <linearGradient id="vane" x1="0" y1="1" x2="0" y2="0"><stop offset="0" stop-color="{DEEP}"/><stop offset="1" stop-color="{TEAL2}"/></linearGradient>
  </defs>
  <polygon points="{hexpts(1)}" fill="{ORANGE}"/>
  <polygon points="{hexpts(0.935)}" fill="url(#bg)"/>
  <g clip-path="url(#inner)">{f()}</g>
  {name_path(n)}
</svg>
'''
if __name__ == "__main__":
    os.makedirs("out", exist_ok=True)
    for f in FEATURES: open(f"out/{f.__name__}.svg", "w").write(sticker(f))
