"""Desenhos dos itens, 32x32 cada, lado a lado. Uso: python arte_itens.py <pasta_arte>
Cada item de scripts/itens.gd tem aqui uma funcao com o mesmo nome; a ordem vem de la."""
import math
import random
import re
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


def pastel(d):
    d.polygon([(3, 10), (26, 5), (29, 21), (6, 27)], fill="#e2a94c")
    d.polygon([(6, 12), (25, 8), (26, 17), (8, 22)], fill="#f3cd7e")
    for i in range(6):
        d.line((4 + i // 3, 12 + i * 3, 6 + i // 3, 12 + i * 3), fill="#a86f22")
        d.line((7 + i * 4, 26 - i, 7 + i * 4, 24 - i), fill="#a86f22")
    for x, y in ((12, 13), (18, 11), (21, 15), (13, 18)):
        d.ellipse((x, y, x + 2, y + 1), fill="#d6963a")


def caldo_de_cana(d):
    d.polygon([(8, 7), (24, 7), (22, 28), (10, 28)], fill="#dfeccb")
    d.polygon([(9, 11), (23, 11), (21, 27), (11, 27)], fill="#a9c24f")
    d.line((12, 12, 13, 26), fill="#cfe07f", width=2)
    d.line((19, 10, 23, 1), fill="#d9483a", width=2)
    d.rectangle((14, 9, 18, 12), fill="#eef6e2")


def cafezinho(d):
    d.polygon([(8, 8), (23, 8), (21, 27), (10, 27)], fill="#dfe8ea")
    d.polygon([(9, 13), (22, 13), (20, 25), (11, 25)], fill="#4b2a1b")
    d.line((9, 13, 22, 13), fill="#8a5a3a")
    for x in (12, 16, 19):
        d.line((x, 15, x, 25), fill="#6b4330")
    for x in (13, 18):
        d.line((x, 5, x + 1, 2), fill="#cfd6d8")


def feijoada(d):
    d.rectangle((1, 13, 30, 16), fill="#5a2c1c")
    d.pieslice((3, 2, 28, 30), 0, 180, fill="#7d3f28")
    d.pieslice((16, 2, 28, 30), 0, 90, fill="#5a2c1c")
    d.ellipse((3, 9, 28, 19), fill="#2b1512")
    for x, y, c in ((7, 11, "#b1543c"), (15, 10, "#c96a4a"), (20, 13, "#b1543c"), (12, 14, "#e3a27c")):
        d.ellipse((x, y, x + 5, y + 3), fill=c)
    d.line((23, 11, 25, 12), fill="#5da63f")


def espetinho(d):
    d.line((4, 29, 28, 3), fill="#d8b27a", width=2)
    for x, y, c in ((8, 18, "#7a3b22"), (12, 13, "#8f4a2c"), (16, 9, "#7a3b22"), (20, 4, "#8f4a2c")):
        d.rounded_rectangle((x, y, x + 7, y + 6), 2, fill=c)
        d.line((x + 2, y + 1, x + 5, y + 1), fill="#c07a50")


def picole(d):
    d.rectangle((14, 21, 17, 30), fill="#dcb67c")
    d.rounded_rectangle((8, 2, 23, 22), 6, fill="#a8dc6a")
    d.rectangle((11, 6, 12, 18), fill="#d5f3a8")
    d.rectangle((18, 6, 19, 18), fill="#83bd48")
    d.ellipse((19, 1, 25, 7), fill=(0, 0, 0, 0))


def pacoca(d):
    d.rectangle((8, 8, 23, 26), fill="#d3a262")
    d.ellipse((8, 4, 23, 12), fill="#e8c084")
    d.ellipse((8, 22, 23, 29), fill="#d3a262")
    for x, y in ((12, 7), (17, 8), (11, 15), (19, 18), (14, 22), (20, 12)):
        d.point((x, y), fill="#9a6c34")
    d.rectangle((8, 15, 23, 20), fill="#c9372c")
    d.line((10, 17, 21, 17), fill="#f7e2b0")


def garrafa(d, vidro, luz, rotulo):
    d.rectangle((13, 2, 18, 9), fill=vidro)
    d.rectangle((13, 1, 18, 3), fill="#c9a23a")
    d.rounded_rectangle((9, 9, 22, 30), 3, fill=vidro)
    d.line((11, 12, 11, 28), fill=luz)
    d.rectangle((9, 15, 22, 24), fill=rotulo)


def cachaca(d):
    garrafa(d, "#cfe3df", "#ffffff", "#f2e6c4")
    d.line((12, 18, 19, 18), fill="#b8382c")
    d.line((13, 21, 18, 21), fill="#3f6f3a")


def agua_de_coco(d):
    d.ellipse((3, 8, 28, 30), fill="#4f9a3f")
    d.ellipse((6, 11, 17, 24), fill="#79bd5c")
    d.ellipse((8, 6, 23, 14), fill="#e9dfc2")
    d.ellipse((11, 8, 20, 12), fill="#bfe0e2")
    d.line((16, 10, 22, 1), fill="#e2574a", width=2)


def banana(d):
    d.pieslice((-6, -8, 28, 28), 10, 95, fill="#f2cf3c")
    d.pieslice((-8, -12, 22, 21), 0, 110, fill=(0, 0, 0, 0))
    d.arc((-5, -7, 27, 27), 15, 90, fill="#c99a1f", width=2)
    d.rectangle((24, 8, 27, 14), fill="#7a5a22")


def polvilho(d):
    d.rounded_rectangle((6, 3, 25, 29), 2, fill="#e8f0f0")
    d.rectangle((6, 3, 25, 9), fill="#2f8f5a")
    d.rectangle((6, 25, 25, 29), fill="#2f8f5a")
    for x, y in ((9, 12), (17, 11), (13, 18)):
        d.ellipse((x, y, x + 6, y + 6), outline="#d9a748", width=2)


def miojo(d):
    d.rectangle((3, 6, 28, 26), fill="#d8402f")
    d.rectangle((3, 6, 5, 26), fill="#f0c33c")
    d.rectangle((26, 6, 28, 26), fill="#f0c33c")
    d.ellipse((8, 11, 23, 24), fill="#f7f1dc")
    for y in (14, 17, 20):
        d.arc((9, y - 2, 15, y + 2), 180, 360, fill="#d99f2b")
        d.arc((15, y - 2, 21, y + 2), 0, 180, fill="#d99f2b")
    d.line((8, 8, 22, 8), fill="#f7f1dc")


def farinha(d):
    d.rounded_rectangle((6, 6, 25, 29), 2, fill="#f0e9d8")
    d.rectangle((8, 3, 23, 7), fill="#d9cfb7")
    d.rectangle((6, 13, 25, 22), fill="#3f7fb5")
    d.line((16, 14, 16, 21), fill="#f2d06a")
    for y in (15, 17, 19):
        d.line((13, y - 1, 15, y + 1), fill="#f2d06a")
        d.line((19, y - 1, 17, y + 1), fill="#f2d06a")


def queijo(d):
    d.polygon([(2, 17), (21, 5), (29, 12), (29, 26), (2, 26)], fill="#f2c94c")
    d.polygon([(2, 17), (21, 5), (29, 12), (29, 15)], fill="#fbe38c")
    for x, y, r in ((7, 20, 4), (17, 19, 3), (22, 21, 4)):
        d.ellipse((x, y, x + r, y + r), fill="#cf9a26")


def molho(d):
    d.rectangle((8, 5, 23, 28), fill="#c9372c")
    d.rectangle((8, 3, 23, 5), fill="#d5dadb")
    d.rectangle((8, 27, 23, 29), fill="#9aa3a6")
    d.rectangle((9, 5, 10, 27), fill="#e8685a")
    d.ellipse((11, 12, 20, 21), fill="#f7f1dc")
    d.ellipse((13, 14, 18, 19), fill="#d8402f")
    d.line((15, 13, 17, 13), fill="#4b8a3a")


def calabresa(d):
    d.arc((3, -6, 29, 25), 10, 170, fill="#9b2f22", width=8)
    d.arc((5, -4, 27, 21), 30, 150, fill="#c9553f", width=2)
    d.rectangle((5, 9, 8, 12), fill="#e8dcc0")
    d.rectangle((24, 9, 27, 12), fill="#e8dcc0")


def manjericao(d):
    d.polygon([(10, 21), (22, 21), (20, 30), (12, 30)], fill="#b8623a")
    d.rectangle((9, 20, 23, 22), fill="#d07c50")
    for x, y in ((5, 9), (18, 8), (12, 3), (9, 13), (16, 14)):
        d.ellipse((x, y, x + 8, y + 6), fill="#3f8f3c")
        d.line((x + 2, y + 3, x + 6, y + 3), fill="#7cc46a")


def presunto(d):
    d.ellipse((2, 4, 23, 20), fill="#e58f94")
    d.ellipse((5, 6, 20, 17), fill="#f3b3b4")
    d.ellipse((10, 9, 14, 13), fill="#f7efe2", outline="#c46c74")
    for x in (10, 19):
        d.ellipse((x, 17, x + 10, 29), fill="#f4e6cf")
        d.line((x + 3, 20, x + 4, 19), fill="#ffffff")


def frango(d):
    d.polygon([(4, 16), (28, 16), (25, 29), (7, 29)], fill="#d5dadb")
    d.rectangle((6, 21, 26, 25), fill="#d8402f")
    for x, y in ((4, 11), (10, 8), (16, 9), (21, 11), (12, 12)):
        d.ellipse((x, y, x + 8, y + 6), fill="#f0d9ae")
        d.line((x + 2, y + 2, x + 6, y + 4), fill="#cda56a")


def requeijao(d):
    d.rounded_rectangle((3, 10, 14, 28), 2, fill="#f4f1e6")
    d.rectangle((3, 8, 14, 11), fill="#3f7fb5")
    d.rectangle((4, 16, 13, 22), fill="#e2473a")
    d.polygon([(13, 21), (27, 13), (30, 17), (30, 28), (13, 28)], fill="#e0922e")
    d.polygon([(13, 21), (27, 13), (30, 17), (30, 20)], fill="#f7c26a")
    d.ellipse((19, 23, 22, 26), fill="#b06a1c")


def goiabada(d):
    d.polygon([(4, 15), (22, 9), (28, 13), (28, 23), (10, 29), (4, 25)], fill="#8f1d25")
    d.polygon([(4, 15), (22, 9), (28, 13), (10, 19)], fill="#cf4450")
    d.line((8, 15, 21, 11), fill="#ee8a90")
    d.line((10, 20, 10, 28), fill="#6d141b")


def rucula(d):
    d.line((16, 29, 16, 12), fill="#8fbf6a", width=2)
    for x, y in ((12, 3), (5, 8), (19, 8), (4, 15), (20, 15)):
        d.ellipse((x, y, x + 8, y + 7), fill="#2f8a3a")
        d.line((x + 2, y + 4, x + 6, y + 3), fill="#86cf74")
    d.rectangle((13, 23, 19, 25), fill="#d8574a")


def caixa_pizza(d):
    d.polygon([(2, 20), (16, 26), (30, 20), (30, 23), (16, 30), (2, 23)], fill="#a9743c")
    d.polygon([(16, 7), (30, 19), (16, 26), (2, 19)], fill="#e6d3ab")
    d.ellipse((10, 13, 22, 21), outline="#c9372c", width=2)
    d.rectangle((15, 16, 17, 18), fill="#4b8a3a")


def lanterna(d):
    d.polygon([(20, 3), (29, 12), (23, 15), (17, 9)], fill="#6f7b86")
    d.polygon([(21, 3), (24, 2), (30, 8), (29, 11)], fill="#ffe88a")
    d.line((19, 13, 6, 26), fill="#3b4652", width=7)
    d.line((17, 12, 6, 23), fill="#66758a")
    d.rectangle((13, 16, 15, 18), fill="#d8402f")


def chave_de_fenda(d):
    d.line((14, 17, 27, 4), fill="#b9c1c4", width=3)
    d.line((15, 16, 27, 4), fill="#eef2f3")
    d.line((5, 27, 14, 18), fill="#d8402f", width=7)
    d.line((5, 25, 12, 18), fill="#f58d6a")


def fita(d):
    d.ellipse((3, 5, 28, 27), fill="#23262b")
    d.ellipse((5, 6, 25, 22), fill="#3d434c")
    d.ellipse((10, 10, 21, 20), fill="#c9a26a")
    d.ellipse((12, 12, 19, 18), fill=(0, 0, 0, 0))
    d.rectangle((25, 18, 30, 24), fill="#23262b")


def pe_de_cabra(d):
    d.line((6, 27, 22, 9), fill="#a8322a", width=4)
    d.arc((16, 2, 28, 14), 190, 20, fill="#a8322a", width=4)
    d.line((6, 25, 21, 8), fill="#e0675a")
    d.line((3, 29, 7, 27), fill="#7a231d", width=3)


def cadeado(d):
    d.arc((9, 2, 22, 20), 180, 360, fill="#b9c1c4", width=3)
    d.rectangle((9, 10, 11, 15), fill="#b9c1c4")
    d.rectangle((20, 10, 22, 15), fill="#b9c1c4")
    d.rounded_rectangle((6, 14, 25, 29), 2, fill="#d9a62e")
    d.line((8, 16, 23, 16), fill="#f7d877")
    d.ellipse((14, 18, 17, 22), fill=E)
    d.rectangle((15, 21, 16, 25), fill=E)


def vassoura(d):
    d.line((27, 2, 14, 17), fill="#b5793e", width=3)
    d.polygon([(10, 15), (17, 21), (10, 30), (2, 23)], fill="#e2b84f")
    for i in range(4):
        d.line((11 + i, 18 + i, 4 + i * 2, 24 + i), fill="#a97e24")
    d.line((10, 15, 17, 21), fill="#c9372c", width=2)


def regador(d):
    d.rectangle((10, 12, 23, 27), fill="#3f8f8a")
    d.rectangle((11, 13, 13, 26), fill="#74c0b8")
    d.line((10, 23, 3, 12), fill="#3f8f8a", width=3)
    d.rectangle((1, 9, 6, 12), fill="#74c0b8")
    d.arc((17, 9, 30, 25), 270, 90, fill="#2b6a66", width=2)
    d.arc((11, 5, 22, 18), 180, 360, fill="#2b6a66", width=2)


def adubo(d):
    d.rounded_rectangle((5, 7, 26, 29), 3, fill="#6f8f3f")
    d.polygon([(9, 3), (22, 3), (24, 8), (7, 8)], fill="#54702c")
    d.rectangle((8, 14, 23, 24), fill="#f0e9d0")
    d.polygon([(12, 22), (15, 16), (18, 22)], fill="#6b4329")
    d.ellipse((14, 14, 19, 17), fill="#4b8a3a")


def radinho(d):
    d.line((22, 9, 28, 1), fill="#b9c1c4")
    d.rounded_rectangle((3, 9, 28, 28), 2, fill="#8a3a2e")
    d.rectangle((3, 9, 28, 11), fill="#b8594a")
    d.ellipse((5, 14, 16, 25), fill="#2b2f36")
    for x, y in ((8, 17), (11, 17), (8, 20), (11, 20), (13, 19)):
        d.point((x, y), fill="#8d99a8")
    d.rectangle((19, 14, 26, 18), fill="#e8dcb0")
    d.line((22, 14, 22, 18), fill="#c9372c")
    d.ellipse((20, 21, 24, 25), fill="#d5dadb")


def chinelo(d):
    for x, y in ((4, 3), (17, 6)):
        d.rounded_rectangle((x, y, x + 10, y + 23), 5, fill="#2f7fc4")
        d.rounded_rectangle((x + 1, y + 1, x + 8, y + 20), 4, fill="#f4f1e6")
        d.line((x + 5, y + 5, x + 1, y + 12), fill="#2f7fc4", width=2)
        d.line((x + 5, y + 5, x + 9, y + 12), fill="#2f7fc4", width=2)


def bola(d):
    d.ellipse((3, 3, 28, 28), fill="#f4f1e6")
    d.pieslice((3, 3, 28, 28), 20, 110, fill="#cfcabb")
    d.ellipse((5, 5, 24, 24), fill="#f4f1e6")
    d.polygon([(15, 11), (20, 15), (18, 20), (12, 20), (10, 15)], fill="#2b2f36")
    for p in ([(13, 3), (18, 3), (16, 6)], [(3, 13), (6, 12), (5, 18)], [(28, 13), (25, 12), (26, 18)], [(8, 26), (12, 25), (12, 28)], [(20, 25), (24, 25), (20, 28)]):
        d.polygon(p, fill="#2b2f36")


def camisa(d):
    d.polygon([(9, 4), (22, 4), (30, 11), (26, 17), (23, 14), (23, 29), (8, 29), (8, 14), (5, 17), (1, 11)], fill="#f4cf3a")
    d.polygon([(12, 4), (19, 4), (16, 9)], fill="#2f8f4a")
    d.line((1, 11, 5, 17), fill="#2f8f4a", width=2)
    d.line((30, 11, 26, 17), fill="#2f8f4a", width=2)
    d.rectangle((14, 14, 18, 15), fill="#2f8f4a")
    d.line((18, 15, 15, 23), fill="#2f8f4a", width=2)


def raspadinha(d):
    d.rectangle((3, 6, 28, 26), fill="#c23b7a")
    d.rectangle((3, 6, 28, 11), fill="#f2c94c")
    for x in (5, 13, 21):
        d.rectangle((x, 14, x + 5, 22), fill="#b9c1c4")
        d.line((x + 1, 20, x + 4, 16), fill="#e9eef0")
    d.rectangle((5, 14, 10, 22), fill="#f7f1dc")
    d.rectangle((7, 16, 8, 20), fill="#2f8f4a")
    d.line((7, 8, 24, 8), fill="#8a2350")


def bigode(d):
    d.pieslice((1, 8, 17, 23), 0, 200, fill="#3a241c")
    d.pieslice((14, 8, 30, 23), -20, 180, fill="#3a241c")
    d.ellipse((9, 10, 17, 18), fill="#3a241c")
    d.ellipse((14, 10, 22, 18), fill="#3a241c")
    d.arc((3, 10, 15, 20), 60, 150, fill="#7a5442")
    d.arc((16, 10, 28, 20), 30, 120, fill="#7a5442")


def muda(d):
    # Saquinho preto de viveiro, com a planta ainda pequena
    d.polygon([(10, 19), (22, 19), (21, 29), (11, 29)], fill="#2f3340")
    d.line((12, 21, 13, 27), fill="#596078")
    d.rectangle((10, 18, 22, 20), fill="#5a3a26")
    d.line((12, 18, 20, 18), fill="#7c5236")
    d.line((16, 18, 16, 8), fill="#3f7a2f")
    for pontas, tom in ((((16, 15), (7, 13), (5, 9), (12, 10)), "#4c9a3c"), (((16, 15), (25, 13), (27, 9), (20, 10)), "#4c9a3c"),
            (((16, 11), (10, 7), (10, 3), (15, 6)), "#7cc95a"), (((16, 11), (22, 7), (22, 3), (17, 6)), "#6abb4c")):
        d.polygon(pontas, fill=tom)
    d.line((16, 14, 8, 10), fill="#a5e07c")
    d.line((16, 14, 24, 10), fill="#a5e07c")


# --- o que sai do bunker: desenhado 8 vezes maior e reduzido, para parecer de verdade ---
G = 8
# folha, luz, sombra e pistilo de cada planta, da mais fraca para a melhor
ERVAS = {
    "": ((112, 116, 62), (158, 152, 92), (62, 58, 34), (120, 84, 46)),
    "_soltinho": ((98, 140, 62), (156, 190, 96), (50, 78, 36), (190, 130, 60)),
    "_flor": ((70, 142, 66), (150, 208, 118), (34, 76, 40), (232, 146, 56)),
    "_gringa": ((104, 168, 88), (206, 234, 168), (48, 96, 54), (250, 140, 40)),
    "_gorila": ((112, 62, 158), (196, 146, 236), (54, 28, 86), (244, 150, 70)),
}


def tom(cor, k):
    return tuple(max(0, min(255, round(c * k))) for c in cor) + (255,)


def meio(a, b, q):
    return tuple(round(x + (y - x) * q) for x, y in zip(a, b))


def folhinha(d, x, y, ang, tam, cor):
    """Folha de sete pontas."""
    for n in range(7):
        a = ang + math.radians((n - 3) * 32)
        c = tam * (0.42, 0.68, 0.92, 1, 0.92, 0.68, 0.42)[n]
        dx, dy = math.sin(a), -math.cos(a)
        lado, volta = [], []
        for p in range(11):
            t = p / 10
            w = c * 0.13 * math.sin(math.pi * t ** 0.75) * (1.0 if p % 2 else 0.72)
            lado.append((x + dx * c * t + dy * w, y + dy * c * t - dx * w))
            volta.append((x + dx * c * t - dy * w, y + dy * c * t + dx * w))
        d.polygon(lado + volta[::-1], fill=tom(cor, 0.8 + 0.07 * n))
        d.line((x, y, x + dx * c * 0.9, y + dy * c * 0.9), fill=tom(cor, 1.35), width=2)


def botao(d, sorte, cx, base, topo, raio, cores, pelos):
    """Uma flor: camadas de gominhos, de baixo para cima, com a luz vindo da esquerda."""
    cor, luz, sombra, pistilo = cores
    y = base
    while y > topo:
        t = (base - y) / (base - topo)
        r = raio * (math.sin(math.pi * (0.22 + 0.74 * t)) ** 0.8)
        for _ in range(int(9 + r / 5)):
            x = cx + sorte.uniform(-1, 1) * r
            k = 0.5 - (x - cx) / (2.4 * r + 1) + sorte.uniform(-0.18, 0.18)
            c = meio(sombra, cor, min(1, k * 1.8)) if k < 0.55 else meio(cor, luz, min(1, (k - 0.55) * 1.7))
            w = raio * sorte.uniform(0.16, 0.26)
            yy = y + sorte.uniform(-4, 4)
            d.ellipse((x - w, yy - w * 1.35, x + w, yy + w * 0.9), fill=tom(sombra, 0.8))
            d.ellipse((x - w + 1.5, yy - w * 1.35, x + w - 1.5, yy + w * 0.6), fill=c + (255,))
        y -= raio * 0.2
    for _ in range(pelos):
        t = sorte.random()
        yy = base - (base - topo) * t
        r = raio * (math.sin(math.pi * (0.22 + 0.74 * t)) ** 0.8)
        x = cx + sorte.uniform(-1, 1) * r
        dx, dy = sorte.uniform(-9, 9), sorte.uniform(-10, 2)
        d.line((x, yy, x + dx * 0.6, yy + dy, x + dx, yy + dy * 0.7), fill=pistilo + (255,), width=3)
    for _ in range(pelos * 2):  # resina
        t = sorte.random()
        x = cx + sorte.uniform(-0.8, 0.8) * raio * (math.sin(math.pi * (0.22 + 0.74 * t)) ** 0.8)
        yy = base - (base - topo) * t
        d.ellipse((x - 1.5, yy - 1.5, x + 1.5, yy + 1.5), fill=tom(luz, 1.25))


def fino(nome):
    coisa, _, tipo = nome.partition("_")
    tipo = "_" + tipo if tipo else ""
    cores = ERVAS[tipo]
    cor, luz, sombra, pistilo = cores
    sorte = random.Random(nome)
    im = Image.new("RGBA", (32 * G, 32 * G), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    if coisa == "semente":
        folhinha(d, 128, 150, 0, 128, meio(cor, luz, 0.2))
        for x, y in ((72, 176), (180, 182), (126, 204)):
            d.ellipse((x - 34, y - 42, x + 34, y + 42), fill=(66, 44, 28, 255))
            d.ellipse((x - 30, y - 39, x + 28, y + 36), fill=(150, 116, 78, 255))
            for _ in range(16):
                a, r = sorte.uniform(0, 6.3), sorte.uniform(4, 25)
                px, py = x + math.cos(a) * r, y + math.sin(a) * r * 1.2
                d.line((px, py, px + sorte.uniform(-9, 9), py + sorte.uniform(4, 14)), fill=(84, 56, 34, 255), width=4)
            d.ellipse((x - 20, y - 28, x - 5, y - 6), fill=(214, 184, 140, 255))
    elif coisa == "folha":
        if tipo == "":  # um pedaco do tijolo, com galho e tudo
            d.polygon([(28, 104), (128, 60), (232, 96), (226, 176), (124, 222), (32, 178)], fill=tom(sombra, 1))
            d.polygon([(28, 104), (128, 60), (232, 96), (124, 142)], fill=tom(cor, 1.12))
            d.polygon([(28, 104), (124, 142), (124, 222), (32, 178)], fill=tom(cor, 0.86))
            for _ in range(420):
                x, y = sorte.uniform(34, 224), sorte.uniform(70, 212)
                if im.getpixel((int(x), int(y)))[3]:
                    c = sorte.choice((luz, cor, sombra, pistilo, (150, 122, 70)))
                    d.line((x, y, x + sorte.uniform(-13, 13), y + sorte.uniform(-6, 6)), fill=tom(c, sorte.uniform(0.7, 1.1)), width=4)
            d.line((150, 78, 214, 40), fill=(122, 104, 62, 255), width=8)
        elif tipo == "_soltinho":  # ja dichavado, num montinho
            for n in range(900):
                t = sorte.random() ** 0.6
                x = 128 + sorte.gauss(0, 1) * 44 * (0.35 + t)
                y = 78 + t * 128 + sorte.uniform(-8, 8)
                if abs(x - 128) > 20 + t * 88:
                    continue
                k = 0.95 - (x - 128) / 260 + sorte.uniform(-0.3, 0.3)
                w = sorte.uniform(4, 10)
                d.ellipse((x - w, y - w * 0.7, x + w, y + w * 0.7), fill=tom(sorte.choice((cor, cor, luz, sombra, pistilo)), k))
        else:
            for a in (-1.25, 1.2, -2.0, 2.05):
                folhinha(d, 128, 176, a, 92, meio(cor, sombra, 0.25))
            d.line((128, 210, 124, 250), fill=tom(sombra, 1.3), width=12)
            raio = {"_flor": 58, "_gringa": 62, "_gorila": 72}[tipo]
            for x, b, t, r in ((86, 206, 116, raio * 0.6), (172, 206, 122, raio * 0.6), (128, 218, 12, raio)):
                botao(d, sorte, x, b, t, r, cores, {"_flor": 26, "_gringa": 46, "_gorila": 30}[tipo])
    else:  # pacote de papel pardo com a fita da cor da planta
        d.polygon([(20, 88), (92, 48), (236, 72), (238, 168), (166, 216), (22, 184)], fill=(92, 62, 36, 255))
        d.polygon([(20, 88), (92, 48), (236, 72), (166, 116)], fill=(214, 172, 118, 255))
        d.polygon([(20, 88), (166, 116), (166, 216), (22, 184)], fill=(178, 134, 84, 255))
        d.polygon([(166, 116), (236, 72), (238, 168), (166, 216)], fill=(132, 94, 56, 255))
        for _ in range(26):
            x, y = sorte.uniform(28, 150), sorte.uniform(108, 192)
            d.line((x, y, x + sorte.uniform(-14, 14), y + sorte.uniform(-12, 12)), fill=(150, 108, 66, 255), width=2)
        f = meio(cor, luz, 0.25) if tipo else (150, 128, 74)
        d.polygon([(82, 100), (108, 105), (108, 204), (82, 198)], fill=tom(f, 1.0))
        d.polygon([(82, 100), (108, 105), (178, 62), (152, 58)], fill=tom(f, 1.25))
        d.polygon([(20, 124), (166, 154), (166, 178), (20, 146)], fill=tom(f, 0.92))
        d.polygon([(166, 154), (238, 108), (238, 130), (166, 178)], fill=tom(f, 0.66))
        d.line((20, 88, 166, 116, 236, 72), fill=(238, 204, 152, 255), width=3)
    pequeno = im.resize((32, 32), Image.LANCZOS)
    # Contorno fino e escuro, para destacar em cima de qualquer fundo
    alfa = pequeno.getchannel("A")
    fora = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    for x, y in ((0, 1), (0, -1), (1, 0), (-1, 0)):
        fora.paste((28, 20, 24, 255), (x, y), alfa)
    fora.alpha_composite(pequeno)
    quadros.append(fora)


def nota_falsa(d):
    d.rectangle((2, 8, 29, 24), fill="#8f6fb0")
    d.rectangle((4, 10, 27, 22), outline="#d9c2ee")
    d.ellipse((17, 11, 25, 21), fill="#d9c2ee")
    for y in (12, 16, 20):
        d.line((7, y, 12, y), fill="#fbf4ff")
    d.line((12, 12, 12, 20), fill="#fbf4ff")
    d.point([(20, 15), (22, 15), (20, 18), (21, 18), (22, 18)], fill="#4c2f5a")


def relogio_falso(d):
    d.rectangle((11, 1, 20, 30), fill="#d9a62e")
    for y in range(2, 30, 3):
        d.line((11, y, 20, y), fill="#9a6f16")
    d.ellipse((5, 7, 26, 25), fill="#f2cf5a")
    d.ellipse((8, 10, 23, 22), fill="#23406b")
    d.line((15, 16, 15, 12), fill="#ffffff")
    d.line((15, 16, 19, 17), fill="#ffffff")
    d.rectangle((26, 15, 28, 17), fill="#d9a62e")


def gatonet(d):
    d.line((8, 12, 3, 2), fill="#8d99a8")
    d.line((23, 12, 28, 2), fill="#8d99a8")
    d.rounded_rectangle((2, 12, 29, 25), 2, fill="#2b2f36")
    d.line((4, 13, 27, 13), fill="#59616e")
    d.rectangle((5, 16, 14, 21), fill="#10351f")
    d.line((7, 18, 12, 18), fill="#5cf08a")
    d.polygon([(19, 21), (19, 16), (21, 18), (24, 18), (26, 16), (26, 21)], fill="#f2a53c")
    d.point([(21, 19), (24, 19)], fill=E)
    d.rectangle((5, 26, 8, 27), fill="#14161a")
    d.rectangle((23, 26, 26, 27), fill="#14161a")


def rg_falso(d):
    d.rounded_rectangle((2, 7, 29, 26), 2, fill="#cfe3c4")
    d.rectangle((2, 7, 29, 10), fill="#3f8f5a")
    d.rectangle((5, 13, 13, 23), fill="#8fb3c9")
    d.ellipse((7, 14, 11, 18), fill="#e0a878")
    d.rectangle((6, 19, 12, 23), fill="#b8382c")
    d.line((7, 17, 11, 17), fill=E)
    for y, x in ((14, 26), (17, 24), (20, 26)):
        d.line((16, y, x, y), fill="#54705c")


def estilingue(d):
    d.line((16, 30, 16, 17), fill="#96622f", width=4)
    d.line((16, 18, 7, 6), fill="#96622f", width=4)
    d.line((16, 18, 25, 6), fill="#96622f", width=4)
    d.line((7, 5, 16, 12), fill="#d8574a", width=2)
    d.line((25, 5, 16, 12), fill="#d8574a", width=2)
    d.rectangle((14, 11, 18, 14), fill="#3a241c")


def taco(d):
    d.line((5, 28, 13, 18), fill="#c9372c", width=3)
    d.line((12, 19, 25, 5), fill="#c98f4e", width=7)
    d.line((13, 16, 23, 5), fill="#ecc489", width=2)
    d.ellipse((2, 26, 7, 30), fill="#8a2a22")


def peixeira(d):
    d.polygon([(11, 17), (27, 2), (29, 4), (28, 9), (15, 21)], fill="#cfd8db")
    d.line((13, 18, 27, 4), fill="#ffffff")
    d.line((4, 28, 12, 20), fill="#6b4329", width=6)
    d.point([(6, 26), (9, 23)], fill="#e2c188")


def soco_ingles(d):
    d.rounded_rectangle((3, 16, 28, 25), 4, fill="#c9a23a")
    for x in (2, 9, 16, 23):
        d.ellipse((x, 7, x + 7, 17), fill="#c9a23a")
        d.ellipse((x + 2, 10, x + 5, 14), fill=(0, 0, 0, 0))
        d.line((x + 2, 8, x + 4, 8), fill="#f7e08c")
    d.line((6, 23, 25, 23), fill="#8f6d1b")


def spray(d):
    d.rectangle((10, 10, 21, 29), fill="#c9372c")
    d.rectangle((11, 10, 12, 28), fill="#ee8272")
    d.rectangle((12, 5, 19, 9), fill="#2b2f36")
    d.rectangle((9, 5, 12, 7), fill="#2b2f36")
    d.ellipse((13, 15, 18, 24), fill="#f2c94c")
    d.line((16, 13, 17, 15), fill="#4b8a3a")
    d.point([(5, 4), (6, 7), (3, 6), (2, 9)], fill="#f2a53c")


def tres_oitao(d):
    d.rectangle((2, 9, 21, 13), fill="#59616e")
    d.line((2, 9, 21, 9), fill="#98a3b0")
    d.rounded_rectangle((13, 8, 22, 17), 2, fill="#3d434c")
    d.line((15, 11, 20, 11), fill="#7d8794")
    d.line((15, 14, 20, 14), fill="#7d8794")
    d.polygon([(20, 9), (25, 9), (30, 26), (23, 28), (20, 17)], fill="#7a4a28")
    d.line((24, 12, 27, 24), fill="#a8703f")
    d.arc((13, 14, 22, 23), 20, 180, fill="#59616e", width=2)
    d.rectangle((24, 6, 26, 9), fill="#59616e")


def caderninho(d):
    d.rounded_rectangle((7, 4, 25, 28), 2, fill="#5b3a86")
    d.rectangle((7, 4, 10, 28), fill="#3a2358")
    d.rectangle((13, 9, 22, 15), fill="#f4f1e6")
    d.line((14, 11, 21, 11), fill="#8a5a44")
    d.line((14, 13, 19, 13), fill="#8a5a44")
    d.line((24, 3, 28, 12), fill="#ffd35a", width=2)
    for y in (7, 13, 19, 25):
        d.point((8, y), fill="#c98cf0")


def pasta(d):
    d.polygon([(3, 9), (12, 9), (15, 12), (29, 12), (29, 27), (3, 27)], fill="#c9a05a")
    d.rectangle((6, 6, 26, 14), fill="#f4f1e6")
    d.rectangle((3, 13, 29, 27), fill="#e2bd74")
    d.line((3, 13, 29, 13), fill="#f5dba0")
    d.rectangle((9, 17, 23, 22), outline="#b8302a")
    d.line((11, 19, 21, 19), fill="#b8302a")


texto = (Path(__file__).parent.parent / "scripts" / "itens.gd").read_text(encoding="utf-8")
nomes = re.findall(r'^\t"(\w+)": \{"tipo"', texto, re.M)
for nome in nomes:
    if re.match("(semente|folha|pacote)(_|$)", nome):
        fino(nome)
    else:
        comida(globals()[nome])
folha_toda = Image.new("RGBA", (32 * len(quadros), 32), (0, 0, 0, 0))
for n, q in enumerate(quadros):
    folha_toda.paste(q, (n * 32, 0))
folha_toda.save(Path(sys.argv[1]) / "itens.png")
print(len(nomes), "itens")
if len(sys.argv) > 2:  # copia ampliada, em fileiras, para conferir
    ver = Image.new("RGB", (11 * 100, (len(quadros) + 10) // 11 * 100), "#5a6472")
    for n, q in enumerate(quadros):
        g = q.resize((96, 96), Image.NEAREST)
        ver.paste(g, (n % 11 * 100 + 2, n // 11 * 100 + 2), g)
    ver.save(sys.argv[2])