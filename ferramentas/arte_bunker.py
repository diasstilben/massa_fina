"""O que fica no bunker e o alcapao que leva ate ele. Uso: python arte_bunker.py <pasta_arte> [copia ampliada]

As plantas (plantas.png) vem de arte_plantas_3d.gd."""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

pasta = Path(sys.argv[1])
E = (36, 26, 28, 255)


def novo(w, h):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def contornar(im):
    fora, a = im.copy(), im.getchannel("A").load()
    for y in range(im.height):
        for x in range(im.width):
            if a[x, y] == 0 and any(
                0 <= x + i < im.width and 0 <= y + j < im.height and a[x + i, y + j]
                for i, j in ((0, 1), (0, -1), (1, 0), (-1, 0))
            ):
                fora.putpixel((x, y), E)
    return fora


def alcapao():
    im, d = novo(32, 32)
    d.rectangle((2, 4, 29, 29), fill="#6b4a2e")
    for x in (9, 16, 23):
        d.line((x, 4, x, 29), fill="#46301f")
    d.rectangle((2, 4, 29, 5), fill="#94683f")
    for y in (9, 23):
        d.rectangle((3, y, 28, y + 2), fill="#59616e")
        for x in (5, 26):
            d.point((x, y + 1), fill="#c3ccd4")
    d.ellipse((12, 13, 19, 20), outline="#d5dadb", width=2)
    return contornar(im)


def escada():
    im, d = novo(32, 64)
    # o buraco por onde entra a luz la de cima
    d.rectangle((3, 1, 28, 8), fill="#e8cf96")
    d.rectangle((3, 1, 28, 3), fill="#fff0c4")
    for x in (7, 22):
        d.rectangle((x, 3, x + 2, 60), fill="#8d99a6")
        d.line((x, 3, x, 60), fill="#c3ccd4")
    for y in range(10, 60, 8):
        d.rectangle((9, y, 22, y + 2), fill="#aab4bf")
        d.line((9, y + 2, 22, y + 2), fill="#66707c")
    return contornar(im)


def tanque():
    im, d = novo(32, 48)
    d.rectangle((5, 38, 8, 45), fill="#59616e")
    d.rectangle((23, 38, 26, 45), fill="#59616e")
    d.rounded_rectangle((3, 8, 28, 39), 5, fill="#2f6fb5")
    d.rectangle((6, 11, 8, 36), fill="#6ea7de")
    d.rectangle((24, 11, 27, 36), fill="#234f82")
    d.ellipse((3, 3, 28, 13), fill="#4b8bcf")
    d.ellipse((7, 5, 24, 11), fill="#9ad4f2")
    for y in (19, 29):
        d.line((3, y, 28, y), fill="#234f82")
    d.rectangle((14, 33, 18, 36), fill="#d8b34c")
    d.rectangle((15, 36, 17, 40), fill="#a8842c")
    return contornar(im)


def mesa():
    im, d = novo(64, 40)
    for x in (4, 55):
        d.rectangle((x, 22, x + 4, 37), fill="#46301f")
    d.rectangle((2, 9, 61, 21), fill="#94683f")
    d.rectangle((2, 21, 61, 27), fill="#6b4a2e")
    d.line((2, 9, 61, 9), fill="#b98653")
    # balanca, papel pardo, barbante e um pacote
    d.rectangle((6, 11, 19, 17), fill="#59616e")
    d.ellipse((6, 5, 19, 11), fill="#c3ccd4")
    d.rectangle((9, 13, 16, 15), fill="#7fe08a")
    d.polygon([(24, 11), (39, 10), (41, 18), (25, 19)], fill="#cfa877")
    d.line((26, 14, 39, 13), fill="#a9824f")
    d.rectangle((46, 6, 58, 17), fill="#b88a55")
    d.rectangle((51, 6, 53, 17), fill="#d5dadb")
    d.line((46, 11, 58, 11), fill="#d5dadb")
    return contornar(im)


def estante():
    im, d = novo(32, 48)
    d.rectangle((3, 3, 28, 44), fill="#3b4048")
    for y in (4, 17, 30, 43):
        d.rectangle((2, y, 29, y + 2), fill="#7d8794")
        d.line((2, y, 29, y), fill="#aab4bf")
    d.rectangle((2, 3, 4, 45), fill="#66707c")
    d.rectangle((27, 3, 29, 45), fill="#66707c")
    for x, y in ((7, 23), (17, 23), (8, 36)):
        d.rectangle((x, y, x + 7, y + 6), fill="#b88a55")
        d.line((x + 3, y, x + 3, y + 6), fill="#d5dadb")
    d.rectangle((18, 9, 24, 16), fill="#3f8f7c")
    return contornar(im)


def lavadora():
    im, d = novo(32, 48)
    d.rounded_rectangle((3, 10, 28, 44), 3, fill="#dfe5ea")
    d.rectangle((25, 13, 28, 43), fill="#aeb9c3")
    d.rectangle((4, 11, 27, 16), fill="#b7c2cc")
    d.rectangle((6, 12, 13, 14), fill="#f6f8fa")
    for x, cor in ((17, "#6fcf6a"), (20, "#ffd35a"), (23, "#ff5f4c")):
        d.rectangle((x, 13, x + 1, 14), fill=cor)
    d.ellipse((6, 19, 25, 38), fill="#8f9ca8")
    d.ellipse((8, 21, 23, 36), fill="#27465e")
    d.line((11, 27, 14, 24), fill="#8fd0dc")
    d.rectangle((4, 41, 27, 43), fill="#b7c2cc")
    return contornar(im)


def quadro_de_luz():
    # A alavanca e a luzinha sao desenhadas pelo jogo
    im, d = novo(32, 48)
    d.line((15, 0, 15, 6), fill="#6d6f7c", width=2)
    d.rounded_rectangle((6, 6, 25, 28), 2, fill="#8f9ca8")
    d.rectangle((7, 7, 24, 8), fill="#c3ccd4")
    d.rectangle((8, 10, 23, 26), fill="#5b6672")
    d.rectangle((9, 10, 17, 26), fill="#39424c")
    d.polygon([(21, 16), (19, 20), (21, 20), (19, 25), (23, 19), (21, 19), (22, 16)], fill="#ffd35a")
    return contornar(im)


def terra(cor, luz, escura):
    im, d = novo(32, 48)
    d.rounded_rectangle((1, 20, 30, 45), 3, fill="#7a5233")
    d.rectangle((1, 38, 30, 45), fill="#5a3b25")
    d.line((3, 20, 28, 20), fill="#a87449")
    d.rectangle((4, 23, 27, 37), fill=cor)
    for x, y in ((6, 25), (13, 28), (20, 24), (24, 31), (9, 33), (17, 34)):
        d.rectangle((x, y, x + 2, y), fill=luz)
        d.rectangle((x + 1, y + 2, x + 3, y + 2), fill=escura)
    return contornar(im)


def lugar():
    im, d = novo(32, 48)
    for x in range(2, 30, 6):
        d.line((x, 21, x + 2, 21), fill="#8d99ae")
        d.line((x, 44, x + 2, 44), fill="#8d99ae")
    for y in range(21, 44, 6):
        d.line((2, y, 2, y + 2), fill="#8d99ae")
        d.line((30, y, 30, y + 2), fill="#8d99ae")
    d.rectangle((12, 31, 20, 33), fill="#8d99ae")
    d.rectangle((15, 28, 17, 36), fill="#8d99ae")
    return im


def bau_sementes():
    im, d = novo(32, 40)
    d.rounded_rectangle((2, 12, 29, 20), 3, fill="#4f8a45")
    d.line((4, 13, 27, 13), fill="#8ed06a")
    d.rectangle((2, 20, 29, 36), fill="#3a6b35")
    for x in (6, 23):
        d.rectangle((x, 12, x + 2, 36), fill="#7d8794")
    d.rectangle((2, 19, 29, 20), fill="#244a22")
    d.rectangle((13, 18, 18, 24), fill="#d8b34c")
    d.point([(15, 21), (16, 21), (15, 22)], fill="#5a4413")
    d.ellipse((10, 26, 15, 33), fill="#c9e59a")
    d.ellipse((17, 27, 21, 33), fill="#c9e59a")
    return contornar(im)


tudo = {"alcapao": alcapao(), "escada": escada(), "tanque": tanque(), "mesa_embalar": mesa(), "estante_bunker": estante(), "bau_sementes": bau_sementes(), "lavadora": lavadora(), "quadro_de_luz": quadro_de_luz()}
for nome, im in tudo.items():
    im.save(pasta / f"{nome}.png")
print(len(tudo), "desenhos do bunker")

if len(sys.argv) > 2:
    ver = Image.new("RGB", (520, 130), "#6a6070")
    x = 2
    for nome in ("alcapao", "escada", "tanque", "mesa_embalar", "estante_bunker", "bau_sementes", "lavadora"):
        ver.paste(tudo[nome], (x, 4), tudo[nome])
        x += tudo[nome].width + 4
    ver.resize((ver.width * 2, ver.height * 2), Image.NEAREST).save(sys.argv[2])
