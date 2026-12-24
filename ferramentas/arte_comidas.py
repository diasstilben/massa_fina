"""Comidas da geladeira, 32x32 cada, lado a lado. Uso: python arte_comidas.py <pasta_arte>
A ordem tem que ser a mesma do campo "quadro" em scripts/comidas.gd."""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

E = "#241a1c"
quadros = []


def comida(desenho):
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    desenho(ImageDraw.Draw(im))
    # contorno escuro de 1 pixel em volta do desenho
    fora = im.copy()
    a = im.getchannel("A").load()
    for y in range(32):
        for x in range(32):
            if a[x, y] == 0 and any(
                0 <= x + i < 32 and 0 <= y + j < 32 and a[x + i, y + j] for i, j in ((0, 1), (0, -1), (1, 0), (-1, 0))
            ):
                fora.putpixel((x, y), (36, 26, 28, 255))
    quadros.append(fora)


def lata(d, base, luz, esc):
    d.rectangle((10, 5, 21, 28), fill=base)
    d.rectangle((11, 5, 13, 28), fill=luz)
    d.rectangle((19, 5, 21, 28), fill=esc)
    d.rectangle((11, 3, 20, 4), fill="#d5dadb")
    d.rectangle((11, 28, 20, 29), fill="#9aa3a6")
    d.line((14, 3, 17, 3), fill="#7c868a")


def cerveja(d):
    lata(d, "#f0b92c", "#ffdc6e", "#c58b1b")
    d.ellipse((10, 11, 21, 22), fill="#f7f1dc", outline="#1f6b45")
    d.ellipse((13, 14, 18, 19), fill="#1f6b45")
    d.line((10, 25, 21, 25), fill="#1f6b45")


def x_tudo(d):
    d.pieslice((3, 3, 28, 25), 180, 360, fill="#c9812f")
    d.arc((5, 5, 25, 22), 190, 290, fill="#eab05e", width=2)
    for x, y in ((10, 8), (15, 6), (20, 8), (13, 11), (22, 11)):
        d.line((x, y, x + 1, y), fill="#fbe9bd")
    d.rectangle((3, 14, 28, 15), fill="#5da63f")
    d.point([(4, 16), (9, 16), (15, 16), (22, 16), (27, 16)], fill="#5da63f")
    d.rectangle((4, 16, 27, 17), fill="#cf3f31")
    d.rectangle((3, 18, 28, 19), fill="#f4c63d")
    d.polygon([(7, 19), (13, 19), (10, 22)], fill="#f4c63d")
    d.rectangle((4, 20, 27, 23), fill="#6b3a22")
    d.line((5, 20, 26, 20), fill="#8a5233")
    d.polygon([(7, 20), (13, 20), (10, 22)], fill="#f4c63d")
    d.rounded_rectangle((4, 24, 27, 28), 2, fill="#c9812f")
    d.line((6, 24, 25, 24), fill="#eab05e")


def coxinha(d):
    d.ellipse((6, 12, 25, 29), fill="#c4752a")
    d.polygon([(7, 19), (15, 3), (17, 3), (24, 19)], fill="#c4752a")
    d.ellipse((8, 14, 18, 25), fill="#dd9742")
    d.polygon([(10, 18), (15, 5), (16, 18)], fill="#dd9742")
    for x, y in ((12, 14), (18, 12), (20, 18), (11, 21), (16, 24), (21, 23), (15, 10), (14, 18)):
        d.point((x, y), fill="#f3c67c")
        d.point((x + 1, y + 1), fill="#9a5318")


def pao_de_queijo(d):
    for x, y in ((12, 4), (3, 14), (16, 14)):
        d.ellipse((x, y, x + 12, y + 11), fill="#dda23f")
        d.ellipse((x + 1, y + 1, x + 9, y + 7), fill="#f3cd76")
        d.ellipse((x + 3, y + 2, x + 6, y + 4), fill="#fce8ae")
        for i, j in ((9, 5), (5, 8), (10, 8)):
            d.point((x + i, y + j), fill="#b1741f")
    d.rectangle((3, 26, 28, 28), fill="#ece7d8")


def marmita(d):
    d.rounded_rectangle((2, 7, 29, 27), 4, fill="#b9c1c4")
    d.rounded_rectangle((4, 9, 27, 24), 3, fill="#e4e9ea")
    d.rectangle((5, 10, 15, 16), fill="#fbf8ec")
    for x, y in ((6, 11), (9, 13), (12, 11), (14, 14), (7, 15)):
        d.point((x, y), fill="#cfc8b2")
    d.rectangle((5, 17, 15, 23), fill="#5b2f22")
    for x, y in ((6, 18), (9, 20), (12, 18), (13, 21), (7, 22)):
        d.rectangle((x, y, x + 1, y), fill="#8d5140")
    d.ellipse((16, 10, 27, 18), fill="#7d4527")
    d.line((18, 12, 24, 15), fill="#a8663f")
    d.rectangle((16, 19, 21, 23), fill="#56a045")
    d.rectangle((22, 19, 26, 23), fill="#d9483a")
    d.point([(17, 20), (19, 22), (20, 20)], fill="#8ccf6b")


def guarana(d):
    lata(d, "#2f9150", "#6cc983", "#1c6236")
    d.ellipse((12, 11, 19, 19), fill="#d53c31")
    d.ellipse((14, 13, 17, 17), fill="#fbf4e2")
    d.point((16, 15), fill=E)
    d.line((13, 22, 18, 22), fill="#fbf4e2")
    d.line((14, 9, 17, 9), fill="#fbf4e2")


def acai(d):
    d.ellipse((3, 7, 28, 19), fill="#4a1f4f")
    d.ellipse((6, 8, 21, 14), fill="#6b3172")
    d.pieslice((3, 1, 28, 29), 0, 180, fill="#e9e3d3")
    d.pieslice((15, 1, 28, 29), 0, 90, fill="#c9c1ac")
    d.ellipse((3, 11, 28, 18), fill="#4a1f4f")
    for x, y in ((7, 9), (12, 12), (8, 14)):
        d.ellipse((x, y, x + 5, y + 3), fill="#f6dc7f", outline="#d8b04a")
    for x, y in ((19, 10), (22, 13), (18, 14), (24, 11), (20, 12)):
        d.rectangle((x, y, x + 1, y), fill="#d29a4c")


def brigadeiro(d):
    for x, y in ((10, 4), (2, 14), (17, 14)):
        d.polygon([(x, y + 7), (x + 12, y + 7), (x + 10, y + 13), (x + 2, y + 13)], fill="#e9c54c")
        for i in (3, 6, 9):
            d.line((x + i, y + 8, x + i, y + 13), fill="#b8902a")
        d.ellipse((x + 1, y, x + 11, y + 10), fill="#4f2a1c")
        for i, j in ((3, 3), (6, 2), (8, 5), (4, 6), (7, 8)):
            d.rectangle((x + i, y + j, x + i + 1, y + j), fill="#8a5538")


def pudim(d):
    d.ellipse((2, 21, 29, 29), fill="#ece7d8")
    d.ellipse((4, 21, 27, 27), fill="#a4531c")
    d.polygon([(8, 9), (23, 9), (26, 24), (5, 24)], fill="#eeb84a")
    d.polygon([(8, 9), (12, 9), (10, 24), (5, 24)], fill="#f9d680")
    d.ellipse((8, 5, 23, 13), fill="#a4531c")
    d.ellipse((13, 7, 18, 10), fill="#5e2c10")
    d.line((10, 7, 13, 6), fill="#d98a45")
    for x, y, h in ((9, 11, 6), (15, 13, 4), (21, 11, 8)):
        d.rectangle((x, y, x + 1, y + h), fill="#a4531c")


def pizza(d):
    d.polygon([(3, 9), (28, 9), (16, 30), (15, 30)], fill="#f0c152")
    for x, y in ((9, 12), (18, 12), (13, 19)):
        d.ellipse((x, y, x + 5, y + 5), fill="#b8382c")
        d.point((x + 1, y + 1), fill="#e58070")
    for x, y in ((15, 13), (12, 17), (19, 20)):
        d.rectangle((x, y, x + 1, y), fill="#4b8a3a")
    d.rounded_rectangle((2, 4, 29, 10), 3, fill="#b87a35")
    d.line((5, 5, 25, 5), fill="#e0ab66")


for f in (cerveja, x_tudo, coxinha, pao_de_queijo, marmita, guarana, acai, brigadeiro, pudim, pizza):
    comida(f)
folha = Image.new("RGBA", (32 * len(quadros), 32), (0, 0, 0, 0))
for n, q in enumerate(quadros):
    folha.paste(q, (n * 32, 0))
folha.save(Path(sys.argv[1]) / "comidas.png")
if len(sys.argv) > 2:  # copia ampliada, para conferir
    folha.crop((0, 0, 320, 32)).resize((1600, 160), Image.NEAREST).save(sys.argv[2])
