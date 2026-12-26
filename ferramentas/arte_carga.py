"""O carro e o caminhao que encostam na rua para levar os pacotes. Uso: python arte_carga.py <pasta_arte>"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

E = (36, 26, 28, 255)


def novo(l, a):
    im = Image.new("RGBA", (l, a), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def pronto(im, sombra):
    """Contorno escuro de 1 pixel e a sombra no chao."""
    l, a = im.size
    tem = im.getchannel("A").load()
    fora = im.copy()
    for y in range(a):
        for x in range(l):
            if not tem[x, y] and any(0 <= x + i < l and 0 <= y + j < a and tem[x + i, y + j] for i, j in ((0, 1), (0, -1), (1, 0), (-1, 0))):
                fora.putpixel((x, y), E)
    fim, d = novo(l, a)
    d.ellipse(sombra, fill=(12, 8, 10, 110))
    fim.alpha_composite(fora)
    return fim


def roda(d, x, y, r):
    d.ellipse((x - r, y - r, x + r, y + r), fill="#201c1f")
    d.ellipse((x - r + 4, y - r + 4, x + r - 4, y + r - 4), fill="#9a9d9b")
    d.ellipse((x - 1, y - 1, x + 1, y + 1), fill="#4c5150")


def caixote(d, x, y, l=13, a=11):
    d.rectangle((x, y, x + l, y + a), fill="#b8854e")
    d.line((x, y, x + l, y), fill="#d9ab72")
    d.rectangle((x + l // 2 - 1, y, x + l // 2 + 1, y + a), fill="#4f9a3f")
    d.rectangle((x, y + a, x + l, y + a), fill="#8a5f34")


def carro():
    """Uma perua verde, com o porta-malas aberto."""
    im, d = novo(96, 64)
    cor, luz, esc = "#4f7a4c", "#86b37c", "#365738"
    d.line((86, 27, 93, 6), fill=esc, width=3)
    d.rounded_rectangle((24, 11, 86, 36), 7, fill=cor)
    d.line((30, 12, 82, 12), fill=luz)
    d.rectangle((28, 8, 78, 9), fill="#59616e")
    for x in (32, 50, 68):
        d.line((x, 9, x, 11), fill="#59616e")
    d.polygon([(28, 31), (33, 17), (46, 17), (46, 31)], fill="#2c3d45")
    d.rectangle((50, 17, 64, 31), fill="#2c3d45")
    d.line((34, 29, 40, 18), fill="#6fa3ad", width=2)
    d.line((53, 29, 58, 18), fill="#6fa3ad", width=2)
    d.rectangle((68, 16, 87, 31), fill="#1c2320")
    caixote(d, 70, 20, 14, 11)
    d.rounded_rectangle((3, 30, 90, 50), 6, fill=cor)
    d.line((8, 31, 86, 31), fill=luz)
    d.rectangle((4, 37, 89, 41), fill="#a8743e")
    d.line((4, 37, 89, 37), fill="#cc9a60")
    d.rectangle((4, 45, 89, 49), fill=esc)
    d.line((48, 32, 48, 47), fill=esc)
    d.rectangle((40, 34, 44, 35), fill="#d5dadb")
    d.rectangle((58, 34, 62, 35), fill="#d5dadb")
    d.rectangle((3, 34, 6, 38), fill="#f3dd8f")
    d.rectangle((87, 34, 90, 39), fill="#c8423a")
    for x in (21, 73):
        roda(d, x, 49, 8)
    return pronto(im, (3, 45, 94, 62))


def caminhao(feirao=False):
    """Caminhao bau, com a porta de tras aberta: o do Paulinho, com um letreiro que nao engana
    ninguem, ou o amarelo do Feirao."""
    bau, luz, sombra, risco, faixa, faixa_luz, cabine, cabine_luz, cabine_esc = (
        ("#f2b632", "#ffdc7a", "#c98a1c", "#dfa226", "#2f8a4a", "#5fc07a", "#2f8a4a", "#7fd598", "#1f6434") if feirao else
        ("#e6e0d0", "#fbf7ea", "#b3aa95", "#d4ccb8", "#c0452f", "#e07058", "#3f7fb5", "#7fb6df", "#2b5b86"))
    im, d = novo(144, 88)
    # bau
    d.rectangle((44, 8, 138, 64), fill=bau)
    d.rectangle((44, 8, 138, 10), fill=luz)
    d.rectangle((44, 60, 138, 64), fill=sombra)
    for x in range(52, 126, 9):
        d.line((x, 11, x, 59), fill=risco)
    d.rectangle((44, 46, 122, 52), fill=faixa)
    d.line((44, 46, 122, 46), fill=faixa_luz)
    if feirao:
        d.fontmode = "1"
        d.rounded_rectangle((52, 16, 116, 40), 3, fill="#c9372c")
        d.line((54, 17, 114, 17), fill="#f07a62")
        fonte = ImageFont.truetype("arialbd.ttf", 15)
        d.text((84, 28), "FEIRÃO", font=fonte, fill="#fff6d8", anchor="mm")
    else:
        # o letreiro: uma cenoura e uma alface
        d.rounded_rectangle((60, 18, 108, 40), 3, fill="#4f9a3f")
        d.rounded_rectangle((62, 20, 106, 38), 2, fill="#f7f1dc")
        d.polygon([(66, 26), (80, 28), (80, 32), (66, 34)], fill="#e8842c")
        d.polygon([(80, 28), (87, 24), (85, 30), (88, 34), (80, 32)], fill="#4f9a3f")
        d.ellipse((90, 23, 103, 36), fill="#5fae4a")
        d.ellipse((93, 26, 100, 33), fill="#a4d67e")
        d.line((96, 25, 96, 35), fill="#3c7a34")
    # a porta aberta, com caixas dentro
    d.rectangle((123, 14, 137, 59), fill="#2a2320")
    caixote(d, 124, 47, 12, 11)
    caixote(d, 124, 35, 12, 11)
    # cabine
    d.polygon([(6, 38), (13, 20), (40, 20), (40, 64), (6, 64)], fill=cabine)
    d.line((14, 20, 40, 20), fill=cabine_luz, width=2)
    d.polygon([(10, 38), (16, 24), (30, 24), (30, 38)], fill="#2c3d45")
    d.line((15, 36, 21, 25), fill="#6fa3ad", width=2)
    d.rectangle((6, 54, 40, 64), fill=cabine_esc)
    d.line((32, 24, 32, 62), fill=cabine_esc)
    d.rectangle((26, 43, 30, 44), fill="#d5dadb")
    d.rectangle((4, 46, 8, 52), fill="#f3dd8f")
    d.rectangle((3, 60, 14, 66), fill="#9aa3a6")
    d.rectangle((40, 60, 138, 68), fill="#38343a")
    d.rectangle((135, 60, 138, 64), fill="#c8423a")
    for x in (24, 98, 120):
        roda(d, x, 71, 10)
    return pronto(im, (3, 66, 142, 86))


arte = Path(sys.argv[1])
carro().save(arte / "carga_carro.png")
caminhao().save(arte / "carga_caminhao.png")
caminhao(True).save(arte / "caminhao_feirao.png")
