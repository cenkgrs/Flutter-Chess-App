#!/usr/bin/env python3
"""Store screenshots and header, built from untouched simulator captures.

Usage: tools/store_frames.py <captures dir> <output dir>

Every capture must be a full 1320x2868 screen (iPhone 17 Pro Max simulator,
status bar set to 9:41). Nothing is cropped, stretched or retouched here: a
capture of any other size is refused, and one that is missing stops the run.
"""
import pathlib
import struct
import subprocess
import sys
import tempfile

CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
SCREEN_W, SCREEN_H = 1320, 2868
DARK, CREAM = "#2A1810", "#F0E4D2"
GOLD, TERRA = "#C9A063", "#B4653C"

# file, theme, tilt in degrees, headline, subhead
FRAMES = [
    ("assistant", "dark", 0, "Every move,<br>explained.",
     "A coach that tells you what to play<br>and why it works."),
    ("levels", "cream", -3, "Start easy.<br>Climb from there.",
     "Eleven levels, from brand new<br>to full engine strength."),
    ("review", "cream", 3, "See where<br>it went wrong",
     "Move-by-move review<br>with engine analysis."),
    ("board", "cream", 0, "Make the<br>board yours",
     "Wood, marble, slate, ice and more,<br>with matching piece sets."),
    ("home", "dark", 0, "Your chess,<br>in one place",
     "Play online, with a friend<br>or against the engine."),
]
# file, left, top, tilt. The outer pair runs off the canvas on purpose.
HEADER = [("puzzle", -190, 300, -9), ("assistant", 440, 170, -5),
          ("review", 2710, 170, 5), ("levels", 3340, 300, 9)]

CSS = """*{margin:0;box-sizing:border-box}
body{position:relative;overflow:hidden;font-family:"Avenir Next";
 -webkit-font-smoothing:antialiased}
svg{position:absolute;inset:0;width:100%;height:100%}
.phone{position:absolute;background:#0b0705;box-shadow:0 0 0 3px #6b5646,
 0 50px 100px rgba(0,0,0,.35)}
.screen{position:relative;width:100%;height:100%;overflow:hidden}
.screen img{display:block;width:100%;height:100%}
.island{position:absolute;left:50%;transform:translateX(-50%);background:#000}
h1{font-weight:700;letter-spacing:-.035em;line-height:1.04}
p{font-weight:500;letter-spacing:-.012em;line-height:1.3}"""


def capture(folder, name):
    path = (folder / f"{name}.png").resolve()
    if not path.exists():
        sys.exit(f"missing capture: {path}")
    size = struct.unpack(">II", path.read_bytes()[16:24])
    if size != (SCREEN_W, SCREEN_H):
        sys.exit(f"{path.name} is {size}, expected {(SCREEN_W, SCREEN_H)}")
    return path.as_uri()


def phone(image, left, top, width, tilt):
    bezel = round(width * .019)
    screen = width - 2 * bezel
    height = round(screen * SCREEN_H / SCREEN_W) + 2 * bezel
    k = screen / SCREEN_W
    return (f'<div class="phone" style="left:{left}px;top:{top}px;'
            f'width:{width}px;height:{height}px;padding:{bezel}px;'
            f'border-radius:{186 * k + bezel}px;transform:rotate({tilt}deg)">'
            f'<div class="screen" style="border-radius:{186 * k}px">'
            f'<img src="{image}"><div class="island" style="top:{42 * k}px;'
            f'width:{375 * k}px;height:{111 * k}px;border-radius:{56 * k}px">'
            '</div></div></div>')


def waves(w, base, rise, fills):
    """Two filled hills with a terracotta and a gold line along the top."""
    def line(y):
        return (f"M-20 {y} C{w * .3} {y - rise} {w * .62} {y - rise} "
                f"{w + 20} {y + rise * .25}")
    back, front = fills
    close = f"L{w + 20} 4000 L-20 4000Z"
    return (f'<svg viewBox="0 0 {w} {2868 if w == 1320 else 1646}">'
            f'<path d="{line(base)} {close}" fill="{back}"/>'
            f'<path d="{line(base + 230)} {close}" fill="{front}"/>'
            f'<path d="{line(base - 60)}" fill="none" stroke="{TERRA}" stroke-width="20"/>'
            f'<path d="{line(base + 90)}" fill="none" stroke="{GOLD}" stroke-width="20"/>'
            '</svg>')


def render(html, size, out):
    with tempfile.TemporaryDirectory() as tmp:
        page = pathlib.Path(tmp) / "page.html"
        page.write_text(html)
        subprocess.run(
            [CHROME, "--headless=new", "--hide-scrollbars",
             "--allow-file-access-from-files", "--force-device-scale-factor=1",
             f"--user-data-dir={tmp}/profile",
             f"--window-size={size[0]},{size[1]}", f"--screenshot={out}",
             page.as_uri()], check=True, capture_output=True)
    print(out)


def document(size, background, body):
    return (f'<!doctype html><meta charset="utf-8"><style>{CSS}'
            f'body{{width:{size[0]}px;height:{size[1]}px;'
            f'background:{background}}}</style>{body}')


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    shots, out = (pathlib.Path(a).resolve() for a in sys.argv[1:])
    images = {n: capture(shots, n) for n in {f[0] for f in FRAMES} | {h[0] for h in HEADER}}
    out.mkdir(parents=True, exist_ok=True)

    for number, (name, theme, tilt, title, sub) in enumerate(FRAMES, 1):
        dark = theme == "dark"
        ink, fills = ((CREAM, ("#3B2417", "#4A2E1D")) if dark
                      else (DARK, ("#DCC7A6", "#3B2417")))
        width = 960 if tilt == 0 else 920
        height = round(width * .962 * SCREEN_H / SCREEN_W + width * .038)
        top = 2868 - height - (70 if tilt == 0 else 100)
        body = (waves(1320, 1700, 260, fills)
                + f'<div style="position:absolute;left:104px;top:150px;color:{ink}">'
                f'<h1 style="font-size:134px">{title}</h1>'
                f'<p style="font-size:58px;margin-top:36px;opacity:.74">{sub}</p></div>'
                + phone(images[name], (1320 - width) // 2, top, width, tilt))
        render(document((1320, 2868), DARK if dark else CREAM, body),
               (1320, 2868), out / f"{number:02}-{name}.png")

    body = (waves(3840, 1330, 170, ("#3B2417", "#DCC7A6"))
            + "".join(phone(images[n], x, y, 690, t) for n, x, y, t in HEADER)
            + f'<div style="position:absolute;left:1170px;width:1500px;top:430px;'
            f'text-align:center;color:{CREAM}"><h1 style="font-size:210px">'
            'Play. Review.<br>Improve.</h1><p style="font-size:76px;'
            'margin-top:44px;opacity:.78">Chess with a coach in your pocket</p></div>')
    render(document((3840, 1646), DARK, body), (3840, 1646),
           out / "header-3840x1646.png")


main()
