"""Icones da HUD, 24x24 cada. Uso: python arte_hud.py <pasta_arte>"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

E = "#14151b"
im = Image.new("RGBA", (120, 24), (0, 0, 0, 0))
d = ImageDraw.Draw(im)
# coracao
for c, r in ((E, 1), ("#d8453c", 0)):
    d.ellipse((3 - r, 4 - r, 12 + r, 13 + r), fill=c)
    d.ellipse((11 - r, 4 - r, 20 + r, 13 + r), fill=c)
    d.polygon([(3 - r, 10), (20 + r, 10), (12, 20 + r), (11, 20 + r)], fill=c)
d.ellipse((5, 6, 9, 9), fill="#f58d84")
d.line((18, 11, 13, 17), fill="#a12c28")
# fatia de pizza
x = 24
d.polygon([(x + 1, 5), (x + 22, 5), (x + 12, 23), (x + 11, 23)], fill=E)
d.polygon([(x + 3, 7), (x + 20, 7), (x + 12, 21)], fill="#efbe4e")
d.rounded_rectangle((x + 1, 2, x + 22, 8), 3, fill=E)
d.rounded_rectangle((x + 2, 3, x + 21, 7), 2, fill="#b87a35")
d.line((x + 4, 4, x + 18, 4), fill="#dba35c")
for a, b in ((7, 9), (13, 10), (10, 15)):
    d.ellipse((x + a, b, x + a + 3, b + 3), fill="#b8382c")


def nota(x, base, claro, escuro):
    d.rounded_rectangle((x + 1, 6, x + 22, 19), 1, fill=E)
    d.rectangle((x + 2, 7, x + 21, 18), fill=base)
    d.rectangle((x + 3, 8, x + 20, 17), outline=claro)
    d.ellipse((x + 8, 9, x + 15, 16), fill=claro)
    d.line((x + 12, 10, x + 12, 15), fill=escuro)
    d.line((x + 10, 12, x + 13, 13), fill=escuro)


nota(48, "#4f9a55", "#a5e39a", "#2d6135")
nota(72, "#7d5590", "#d9a6e8", "#4c2f5a")
for a, b in ((75, 10), (90, 15), (86, 9)):
    d.rectangle((a, b, a + 1, b + 1), fill="#3f2a1c")
# lua, para o sono
x = 96
lua = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
l = ImageDraw.Draw(lua)
l.ellipse((2, 2, 21, 21), fill=E)
l.ellipse((3, 3, 20, 20), fill="#f2dc8a")
l.ellipse((9, 0, 24, 15), fill=E)
l.ellipse((10, -1, 25, 14), fill=(0, 0, 0, 0))
l.ellipse((6, 13, 8, 15), fill="#cdb25a")
im.paste(lua, (x, 0))
im.save(Path(sys.argv[1]) / "hud.png")
