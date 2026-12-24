"""Bicicleta parada e o personagem pedalando. Uso: python arte_bicicleta.py <pasta_arte>
Roda depois de arte.py, porque usa a folha do personagem (jogador.png)."""
import math
import sys
from pathlib import Path
from PIL import Image, ImageDraw

pasta = Path(sys.argv[1])
E = (36, 26, 28, 255)
PNEU, ARO, QUADRO, LUZ = "#2b2f36", "#aeb7ba", "#c9372c", "#ee7d6b"
L, A = 48, 48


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


def roda(d, cx, cy, passo):
    d.ellipse((cx - 8, cy - 8, cx + 8, cy + 8), outline=PNEU, width=2)
    for k in range(3):
        ang = math.radians(passo * 22 + k * 60)
        x, y = math.cos(ang) * 5.5, math.sin(ang) * 5.5
        d.line((cx - x, cy - y, cx + x, cy + y), fill=ARO)


def de_lado(d, base, passo):
    """Virada para a direita, com as rodas encostando em base."""
    cy = base - 8
    roda(d, 11, cy, passo)
    roda(d, 37, cy, passo)
    d.line((11, cy, 18, cy - 11), fill=QUADRO, width=2)
    d.line((11, cy, 22, cy), fill=QUADRO, width=2)
    d.line((22, cy, 18, cy - 12), fill=QUADRO, width=2)
    d.line((18, cy - 10, 33, cy - 11), fill=LUZ, width=2)
    d.line((22, cy, 33, cy - 11), fill=QUADRO, width=2)
    d.line((37, cy, 32, cy - 15), fill=QUADRO, width=2)
    d.line((14, cy - 13, 21, cy - 13), fill=PNEU, width=3)
    d.line((31, cy - 16, 36, cy - 16), fill=PNEU, width=2)
    d.ellipse((20, cy - 2, 24, cy + 2), fill=ARO)


def de_frente(d, base, costas):
    d.rounded_rectangle((22, base - 17, 25, base), 2, fill=PNEU)
    d.line((23, base - 14, 23, base - 3), fill="#59616e")
    if costas:
        d.rounded_rectangle((18, base - 20, 29, base - 16), 2, fill=PNEU)
        d.rectangle((22, base - 15, 25, base - 13), fill=LUZ)
    else:
        d.line((21, base - 17, 21, base - 7), fill=QUADRO)
        d.line((26, base - 17, 26, base - 7), fill=QUADRO)
        d.line((13, base - 18, 34, base - 18), fill="#59616e", width=2)
        d.rectangle((12, base - 19, 15, base - 17), fill=PNEU)
        d.rectangle((32, base - 19, 35, base - 17), fill=PNEU)
        d.ellipse((21, base - 21, 26, base - 16), fill="#ffe88a")


parada = Image.new("RGBA", (L, 32), (0, 0, 0, 0))
de_lado(ImageDraw.Draw(parada), 29, 0)
parada = contornar(parada)
com_sombra = Image.new("RGBA", (L, 32), (0, 0, 0, 0))
ImageDraw.Draw(com_sombra).ellipse((4, 26, 44, 31), fill=(12, 8, 10, 95))
com_sombra.alpha_composite(parada)
com_sombra.save(pasta / "bicicleta.png")

# uma folha para cada roupa com que ele anda na rua
for roupa, manga in (("_casa", "#3f8f5a"), ("", "#e2ddd0")):
    gente = Image.open(pasta / f"jogador{roupa}.png").convert("RGBA")
    folha = Image.new("RGBA", (L * 4, A * 4), (0, 0, 0, 0))
    for lado in range(4):  # baixo, cima, esquerda, direita
        for passo in range(4):
            q = Image.new("RGBA", (L, A), (0, 0, 0, 0))
            ImageDraw.Draw(q).ellipse((6 if lado > 1 else 14, 41, 42 if lado > 1 else 33, 47), fill=(12, 8, 10, 95))
            # so o que e opaco: a sombra de quem anda a pe nao serve aqui
            corpo = gente.crop((passo * 32, (3 if lado > 1 else lado) * 44, passo * 32 + 32, (3 if lado > 1 else lado) * 44 + 44))
            corpo.putalpha(corpo.getchannel("A").point(lambda v: 255 if v == 255 else 0))
            bici = Image.new("RGBA", (L, A), (0, 0, 0, 0))
            d = ImageDraw.Draw(bici)
            if lado > 1:
                de_lado(d, 45, passo)
                q.alpha_composite(contornar(bici))
                q.alpha_composite(corpo.crop((0, 0, 32, 40)), (5, 0))
                # perna e guidao por cima
                frente = Image.new("RGBA", (L, A), (0, 0, 0, 0))
                f = ImageDraw.Draw(frente)
                f.line((37, 37, 32, 22), fill=QUADRO, width=2)
                f.line((30, 21, 36, 21), fill=PNEU, width=2)
                f.rectangle((26, 24, 31, 26), fill=manga)
                q.alpha_composite(contornar(frente))
            else:
                de_frente(d, 45, lado == 1)
                q.alpha_composite(corpo.crop((0, 0, 32, 40)), (8, 0))
                q.alpha_composite(contornar(bici))
            if lado == 2:
                q = q.transpose(Image.FLIP_LEFT_RIGHT)
            folha.paste(q, (passo * L, lado * A))
    folha.save(pasta / f"jogador_bicicleta{roupa}.png")
if len(sys.argv) > 2:
    ver = Image.new("RGB", (L * 4, A * 4 + 32), "#807c74")
    ver.paste(folha, (0, 0), folha)
    ver.paste(com_sombra, (0, A * 4), com_sombra)
    ver.resize((ver.width * 4, ver.height * 4), Image.NEAREST).save(sys.argv[2])
