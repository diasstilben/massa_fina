"""Moto, carros e os icones das obras. Uso: python arte_veiculos.py <pasta_arte> [copia ampliada]
Roda depois de arte.py e arte_bicicleta.py, porque usa o personagem e a bicicleta.

Cada folha tem 4 passos por 4 lados (baixo, cima, esquerda, direita), como a do
personagem. obras.png segue a ordem de Obras.ICONES, com 32x32 cada."""
import math
import sys
from pathlib import Path
from PIL import Image, ImageDraw

pasta = Path(sys.argv[1])
E = (36, 26, 28, 255)
VIDRO, BRILHO, PNEU, ARO = "#2c3d45", "#6fa3ad", "#201c1f", "#9a9d9b"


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


def roda(d, x, y, r, passo):
    d.ellipse((x - r, y - r, x + r, y + r), fill=PNEU)
    d.ellipse((x - r + 4, y - r + 4, x + r - 4, y + r - 4), fill=ARO)
    ang = math.radians(passo * 45)
    dx, dy = math.cos(ang) * (r - 5), math.sin(ang) * (r - 5)
    d.line((x - dx, y - dy, x + dx, y + dy), fill="#4c5150")


# --- carros: 96x64, desenhados virados para a esquerda ---

CARROS = {
    "besouro": ("#4f9ad0", "#a4d4f2", "#2f6a9a"),
    "picape": ("#b8402f", "#ea8a72", "#7a281e"),
    "carrao": ("#2b2e3a", "#7a8296", "#15161d"),
}


def carro_de_lado(tipo, passo):
    cor, luz, esc = CARROS[tipo]
    im, d = novo(96, 64)
    b = passo % 2  # balanca um pouquinho
    if tipo == "besouro":
        d.pieslice((22, 10 + b, 76, 62 + b), 180, 360, fill=cor)
        d.pieslice((28, 16 + b, 70, 54 + b), 180, 360, fill=VIDRO)
        d.rectangle((47, 14 + b, 51, 36 + b), fill=cor)
        d.line((33, 33 + b, 41, 21 + b), fill=BRILHO, width=2)
        d.line((56, 33 + b, 62, 23 + b), fill=BRILHO, width=2)
        d.rounded_rectangle((6, 31 + b, 90, 49 + b), 8, fill=cor)
        d.pieslice((4, 28 + b, 34, 62 + b), 180, 360, fill=esc)
        d.pieslice((62, 28 + b, 92, 62 + b), 180, 360, fill=esc)
        d.line((36, 33 + b, 60, 33 + b), fill=luz)
        d.rectangle((34, 45 + b, 62, 49 + b), fill="#d5dadb")
        rodas, r = (19, 77), 9
    elif tipo == "picape":
        d.rounded_rectangle((22, 8 + b, 56, 40 + b), 6, fill=cor)
        d.rounded_rectangle((26, 13 + b, 52, 29 + b), 3, fill=VIDRO)
        d.line((30, 27 + b, 38, 15 + b), fill=BRILHO, width=2)
        d.rounded_rectangle((3, 28 + b, 92, 49 + b), 4, fill=cor)
        d.rectangle((58, 25 + b, 92, 30 + b), fill=esc)
        # caixas de pizza na cacamba
        d.rectangle((62, 16 + b, 80, 24 + b), fill="#d6ac78")
        d.line((62, 20 + b, 80, 20 + b), fill="#8f6636")
        d.rectangle((68, 17 + b, 74, 19 + b), fill="#c9372c")
        d.line((6, 31 + b, 55, 31 + b), fill=luz)
        d.rectangle((3, 44 + b, 92, 49 + b), fill=esc)
        rodas, r = (20, 75), 10
    else:
        d.polygon([(28, 31 + b), (42, 16 + b), (64, 16 + b), (80, 31 + b)], fill=esc)
        d.polygon([(33, 30 + b), (44, 19 + b), (52, 19 + b), (52, 30 + b)], fill=VIDRO)
        d.polygon([(55, 30 + b), (55, 19 + b), (63, 19 + b), (73, 30 + b)], fill=VIDRO)
        d.line((39, 28 + b, 46, 20 + b), fill=BRILHO, width=2)
        d.polygon([(3, 38 + b), (14, 30 + b), (88, 29 + b), (93, 34 + b), (92, 49 + b), (4, 49 + b)], fill=cor)
        d.line((14, 31 + b, 88, 30 + b), fill=luz)
        d.line((8, 41 + b, 90, 41 + b), fill="#e2b83a")
        d.rectangle((84, 24 + b, 93, 26 + b), fill=esc)
        d.rectangle((86, 26 + b, 88, 30 + b), fill=esc)
        d.rectangle((4, 46 + b, 92, 49 + b), fill=esc)
        rodas, r = (20, 76), 9
    d.line((52, 33 + b, 52, 44 + b), fill=esc)
    d.rectangle((44, 37 + b, 48, 38 + b), fill="#d5dadb")
    d.rectangle((3, 35 + b, 7, 39 + b), fill="#ffe88a")
    d.rectangle((88, 35 + b, 92, 39 + b), fill="#e2473a")
    for x in rodas:
        roda(d, x, 48, r, passo)
    return contornar(im)


def carro_de_frente(tipo, costas, passo):
    cor, luz, esc = CARROS[tipo]
    im, d = novo(96, 64)
    b = passo % 2
    baixo = {"besouro": 0, "picape": 0, "carrao": 6}[tipo]
    for x in (26, 61):
        d.rounded_rectangle((x, 44, x + 9, 58), 2, fill=PNEU)
    if tipo == "besouro":
        d.pieslice((27, 6 + b, 68, 50 + b), 180, 360, fill=cor)
        d.rounded_rectangle((33, 13 + b, 62, 27 + b), 5, fill=VIDRO)
        d.rounded_rectangle((24, 27 + b, 71, 52 + b), 10, fill=cor)
        d.pieslice((36, 22 + b, 59, 52 + b), 180, 360, fill=luz if not costas else esc)
    else:
        d.rounded_rectangle((29, 8 + baixo + b, 66, 36 + b), 6, fill=esc if tipo == "carrao" else cor)
        d.rounded_rectangle((32, 12 + baixo + b, 63, 27 + b), 3, fill=VIDRO)
        d.rounded_rectangle((23, 27 + b, 72, 53 + b), 5, fill=cor)
        d.line((27, 29 + b, 68, 29 + b), fill=luz)
    d.line((37, 24 + b, 44, 15 + baixo + b), fill=BRILHO, width=2)
    if tipo == "picape" and costas:
        d.rectangle((27, 24 + b, 68, 40 + b), fill=esc)
        d.rectangle((34, 16 + b, 61, 28 + b), fill="#d6ac78")
        d.line((34, 22 + b, 61, 22 + b), fill="#8f6636")
        d.rectangle((44, 18 + b, 51, 20 + b), fill="#c9372c")
    farol = "#e2473a" if costas else "#ffe88a"
    if tipo == "carrao":
        d.rectangle((26, 35 + b, 36, 38 + b), fill=farol)
        d.rectangle((59, 35 + b, 69, 38 + b), fill=farol)
        d.line((38, 36 + b, 57, 36 + b), fill="#e2b83a")
    else:
        d.ellipse((26, 33 + b, 34, 41 + b), fill=farol)
        d.ellipse((61, 33 + b, 69, 41 + b), fill=farol)
    d.rectangle((25, 47 + b, 70, 50 + b), fill="#d5dadb" if tipo != "carrao" else esc)
    d.rectangle((40, 43 + b, 55, 48 + b), fill="#e9e5da")
    d.line((43, 45 + b, 52, 45 + b), fill="#59616e")
    return contornar(im)


def com_sombra(im, area):
    fim, d = novo(*im.size)
    d.ellipse(area, fill=(12, 8, 10, 105))
    fim.alpha_composite(im)
    return fim


def folha_de(quadro, w, h):
    """Junta quadro(lado, passo) na ordem baixo, cima, esquerda, direita."""
    im = Image.new("RGBA", (w * 4, h * 4), (0, 0, 0, 0))
    for lado in range(4):
        for passo in range(4):
            im.paste(quadro(lado, passo), (passo * w, lado * h))
    return im


def quadro_do_carro(tipo):
    def quadro(lado, passo):
        if lado < 2:
            return com_sombra(carro_de_frente(tipo, lado == 1, passo), (20, 46, 75, 62))
        im = com_sombra(carro_de_lado(tipo, passo), (3, 46, 94, 62))
        return im if lado == 2 else im.transpose(Image.FLIP_LEFT_RIGHT)
    return quadro


# --- moto: 64x56, virada para a direita ---

COR, LUZ, ESC = "#2f6fb5", "#86b8ec", "#1d4676"
# as duas roupas com que ele anda na rua, e a cor da manga de cada uma
ROUPAS = {"": "#e2ddd0", "_casa": "#3f8f5a"}
gente = {roupa: Image.open(pasta / f"jogador{roupa}.png").convert("RGBA") for roupa in ROUPAS}


def moto_de_lado(d, passo, base=52):
    cy = base - 7
    roda(d, 14, cy, 7, passo)
    roda(d, 50, cy, 7, passo)
    d.line((50, cy, 44, cy - 18), fill="#aeb7ba", width=2)
    d.polygon([(18, cy - 9), (38, cy - 9), (43, cy - 14), (46, cy - 9), (38, cy + 2), (22, cy + 2)], fill=COR)
    d.line((20, cy - 9, 38, cy - 9), fill=LUZ)
    d.rectangle((25, cy - 3, 34, cy + 3), fill="#59616e")
    d.rounded_rectangle((15, cy - 13, 34, cy - 10), 1, fill="#2b2224")
    d.line((10, cy + 1, 26, cy + 3), fill="#c3ccd4", width=2)
    # bau de entrega
    d.rectangle((3, cy - 27, 17, cy - 13), fill="#c9372c")
    d.line((3, cy - 27, 17, cy - 27), fill="#ee7d6b")
    d.rectangle((6, cy - 24, 14, cy - 17), fill="#f4f1e6")
    d.polygon([(7, cy - 23), (13, cy - 23), (10, cy - 18)], fill="#e3b04b")
    d.rectangle((48, cy - 15, 52, cy - 11), fill="#ffe88a")


def corpo(lado, passo, roupa):
    linha = 3 if lado > 1 else lado
    im = gente[roupa].crop((passo * 32, linha * 44, passo * 32 + 32, linha * 44 + 44))
    im.putalpha(im.getchannel("A").point(lambda v: 255 if v == 255 else 0))
    return im


def moto_montada(lado, passo, roupa):
    im, d = novo(64, 56)
    if lado > 1:
        moto_de_lado(d, passo)
        q = contornar(im)
        q.alpha_composite(corpo(lado, 0, roupa).crop((0, 0, 32, 36)), (14, 2))
        frente, f = novo(64, 56)
        f.line((40, 27, 48, 27), fill=PNEU, width=2)
        f.rectangle((34, 28, 41, 30), fill=ROUPAS[roupa])
        f.polygon([(26, 36), (38, 36), (40, 41), (28, 41)], fill=COR)
        q.alpha_composite(contornar(frente))
        q = com_sombra(q, (5, 46, 58, 55))
        return q if lado == 3 else q.transpose(Image.FLIP_LEFT_RIGHT)
    d.rounded_rectangle((28, 34, 35, 52), 3, fill=PNEU)
    if lado == 1:
        d.rectangle((23, 24, 40, 40), fill="#c9372c")
        d.line((23, 24, 40, 24), fill="#ee7d6b")
        d.rectangle((26, 28, 37, 36), fill="#f4f1e6")
        d.polygon([(28, 29), (35, 29), (31, 35)], fill="#e3b04b")
        d.rectangle((29, 42, 34, 44), fill="#e2473a")
    else:
        d.polygon([(25, 32), (38, 32), (36, 43), (27, 43)], fill=COR)
        d.line((19, 31, 44, 31), fill="#59616e", width=2)
        d.rectangle((17, 30, 20, 32), fill=PNEU)
        d.rectangle((43, 30, 46, 32), fill=PNEU)
        d.ellipse((28, 33, 35, 40), fill="#ffe88a")
    q = Image.new("RGBA", (64, 56), (0, 0, 0, 0))
    q.alpha_composite(corpo(lado, 0, roupa).crop((0, 0, 32, 38)), (16, 4))
    q.alpha_composite(contornar(im))
    return com_sombra(q, (20, 46, 43, 55))


parada, d = novo(64, 56)
moto_de_lado(d, 0)
parada = com_sombra(contornar(parada), (5, 46, 58, 55))

tudo = {"moto_parada": parada}
for roupa in ROUPAS:
    tudo["jogador_moto" + roupa] = folha_de(lambda lado, passo: moto_montada(lado, passo, roupa), 64, 56)
for tipo in CARROS:
    tudo[tipo] = folha_de(quadro_do_carro(tipo), 96, 64)


# --- icones ---

def i_forno(d):
    d.pieslice((3, 4, 28, 40), 180, 360, fill="#c9603a")
    d.rectangle((3, 21, 28, 28), fill="#a8482a")
    for x, y in ((6, 13), (20, 10), (13, 6)):
        d.rectangle((x, y, x + 5, y + 2), fill="#e2855c")
    d.pieslice((9, 12, 22, 36), 180, 360, fill="#2b1a16")
    d.rectangle((9, 24, 22, 26), fill="#2b1a16")
    d.polygon([(11, 26), (13, 18), (15, 22), (17, 16), (20, 26)], fill="#ff9a2e")
    d.polygon([(14, 26), (16, 20), (18, 26)], fill="#ffe25a")


def i_receita(d):
    d.rectangle((5, 3, 26, 28), fill="#8a2f2a")
    d.rectangle((8, 4, 27, 26), fill="#f8f1de")
    d.polygon([(12, 8), (23, 8), (17, 19)], fill="#f2c04a")
    d.rectangle((11, 6, 24, 8), fill="#c07a34")
    d.point([(15, 11), (19, 11), (17, 14)], fill="#d0392b")
    d.line((11, 22, 23, 22), fill="#b9ab8e")
    d.line((11, 24, 20, 24), fill="#b9ab8e")


def i_fama(d):
    d.polygon([(4, 13), (11, 12), (24, 4), (24, 25), (11, 18), (4, 18)], fill="#e2473a")
    d.polygon([(11, 12), (24, 4), (24, 10), (11, 14)], fill="#ff8a70")
    d.rectangle((8, 18, 12, 26), fill="#8a2f2a")
    for y0, y1 in ((9, 6), (15, 15), (21, 24)):
        d.line((26, y0, 30, y1), fill="#ffd35a", width=2)


def i_varanda(d):
    d.pieslice((3, 2, 28, 26), 180, 360, fill="#e2473a")
    d.pieslice((10, 2, 21, 26), 180, 360, fill="#f4f1e6")
    d.line((16, 13, 16, 28), fill="#8a5a34", width=2)
    d.rectangle((6, 20, 25, 22), fill="#b07a48")
    d.line((8, 22, 8, 28), fill="#8a5a34")
    d.line((23, 22, 23, 28), fill="#8a5a34")


def i_irrigacao(d):
    d.rectangle((2, 4, 29, 8), fill="#7d8794")
    d.line((2, 5, 29, 5), fill="#c3ccd4")
    for x in (7, 16, 25):
        d.rectangle((x - 2, 8, x + 1, 11), fill="#59616e")
        d.polygon([(x, 13), (x - 3, 19), (x + 3, 19)], fill="#4fa8f0")
        d.ellipse((x - 3, 17, x + 3, 23), fill="#4fa8f0")
        d.point((x - 1, 19), fill="#d6f0ff")
    d.line((3, 28, 28, 28), fill="#5a9a3f", width=2)


def i_estufa(d):
    d.line((16, 1, 16, 5), fill="#59616e", width=2)
    d.polygon([(10, 5), (22, 5), (28, 13), (4, 13)], fill="#8a4fc0")
    d.polygon([(10, 5), (15, 5), (12, 13), (4, 13)], fill="#c08af0")
    d.polygon([(6, 14), (26, 14), (30, 25), (2, 25)], fill="#f0b8e8")
    d.line((16, 28, 16, 19), fill="#3c6b2c", width=2)
    d.ellipse((9, 17, 16, 22), fill="#4f9a3a")
    d.ellipse((16, 16, 23, 21), fill="#6db850")
    d.rectangle((10, 27, 22, 29), fill="#6e4d36")


def i_caixa(d):
    d.rectangle((8, 4, 24, 12), fill="#59616e")
    d.rectangle((10, 6, 22, 10), fill="#a5e39a")
    d.polygon([(6, 13), (26, 13), (29, 23), (3, 23)], fill="#c9ccd0")
    for y in (15, 18):
        for x in range(9, 24, 4):
            d.rectangle((x, y, x + 2, y + 1), fill="#59616e")
    d.rectangle((3, 23, 29, 28), fill="#7d8794")
    d.rectangle((13, 25, 19, 26), fill="#ffd35a")


def i_pedido(d):
    d.rectangle((6, 4, 24, 28), fill="#f8f5ec")
    d.rectangle((6, 4, 24, 8), fill="#c9372c")
    for y in (12, 16, 20):
        d.line((9, y, 20, y), fill="#8d99ae")
    d.line((28, 10, 17, 25), fill="#e2b83a", width=3)
    d.point((16, 26), fill="#2b2224")


def i_meta(d):
    pontos = []
    for k in range(10):
        r = 14 if k % 2 == 0 else 6
        ang = math.radians(-90 + k * 36)
        pontos.append((16 + math.cos(ang) * r, 17 + math.sin(ang) * r))
    d.polygon(pontos, fill="#ffd35a")
    d.polygon([pontos[0], pontos[9], (16, 17), pontos[1]], fill="#fff0a0")


def i_perigo(d):
    d.polygon([(16, 3), (30, 28), (2, 28)], fill="#ffd35a")
    d.rectangle((15, 11, 17, 20), fill="#2b1a16")
    d.rectangle((15, 23, 17, 25), fill="#2b1a16")


def i_dica(d):
    d.ellipse((7, 3, 24, 20), fill="#ffe88a")
    d.ellipse((10, 6, 15, 11), fill="#ffffff")
    d.rectangle((12, 19, 19, 23), fill="#ffd35a")
    d.rectangle((12, 24, 19, 28), fill="#7d8794")
    d.line((12, 26, 19, 26), fill="#c3ccd4")


def i_contador(d):
    d.rounded_rectangle((5, 3, 24, 28), 2, fill="#3f4a5c")
    d.rectangle((8, 6, 21, 11), fill="#a5e39a")
    for y in (14, 18, 22):
        for x in (8, 13, 18):
            d.rectangle((x, y, x + 3, y + 2), fill="#ffb04a" if (x, y) == (18, 22) else "#dfe5ea")
    d.ellipse((18, 16, 30, 28), fill="#ffd35a")
    d.line((24, 19, 24, 25), fill="#a8781c", width=2)


def i_lavadora(d):
    d.rounded_rectangle((3, 3, 28, 29), 3, fill="#dfe5ea")
    d.rectangle((5, 5, 26, 8), fill="#b7c2cc")
    d.point([(21, 6), (24, 6)], fill="#ff5f4c")
    d.ellipse((7, 10, 24, 27), fill="#8f9ca8")
    d.ellipse((9, 12, 22, 25), fill="#3f86b8")
    d.rectangle((11, 17, 16, 20), fill="#b57be0")
    d.rectangle((15, 21, 20, 23), fill="#7fd08a")
    d.line((12, 15, 14, 13), fill="#d6f0ff")


def i_salao(d):
    d.rectangle((2, 5, 29, 27), fill="#a85a40")
    d.rectangle((5, 8, 26, 24), fill="#f0d9a8")
    for x in (7, 18):
        d.ellipse((x, 12, x + 7, 19), fill="#c9402f")
        d.rectangle((x + 3, 19, x + 4, 23), fill="#6b4226")
    d.polygon([(30, 16), (24, 11), (24, 21)], fill="#6fe06a")


def i_cozinha(d):
    d.rectangle((3, 4, 28, 28), fill="#8fb0bf")
    d.rectangle((3, 4, 28, 9), fill="#c9d8de")
    d.rectangle((6, 14, 14, 26), fill="#59616e")
    d.rectangle((8, 18, 12, 22), fill="#ff9a4d")
    d.rectangle((18, 12, 25, 26), fill="#dfe5ea")
    d.line((18, 18, 25, 18), fill="#8f9ca8")


def i_forno2(d):
    for x, y in ((2, 3), (12, 13)):
        d.rounded_rectangle((x, y, x + 17, y + 14), 3, fill="#b8553c")
        d.rectangle((x + 3, y + 5, x + 14, y + 12), fill="#2b1a16")
        d.polygon([(x + 5, y + 12), (x + 9, y + 6), (x + 13, y + 12)], fill="#ffb04a")


def i_geladeira2(d):
    for x, y, cor in ((3, 2, "#c9d8de"), (15, 6, "#eef3f6")):
        d.rounded_rectangle((x, y, x + 13, y + 22), 2, fill=cor)
        d.line((x, y + 8, x + 13, y + 8), fill="#7d8c98")
        d.rectangle((x + 10, y + 3, x + 11, y + 6), fill="#59616e")
        d.rectangle((x + 10, y + 11, x + 11, y + 16), fill="#59616e")


def i_bunker_maior(d):
    d.rectangle((2, 4, 29, 28), fill="#5a4a52")
    d.rectangle((5, 9, 19, 26), fill="#8a7a80")
    d.rectangle((7, 20, 13, 25), fill="#7a4a2a")
    d.polygon([(10, 11), (15, 20), (5, 20)], fill="#5cba5a")
    d.line((18, 26, 28, 9), fill="#c99a5a", width=3)
    d.arc((16, 3, 31, 17), 190, 330, fill="#d5dbe2", width=3)


def i_reforma(d):
    d.polygon([(16, 3), (30, 15), (2, 15)], fill="#c9402f")
    d.rectangle((5, 15, 26, 28), fill="#f0d9a8")
    d.rectangle((9, 19, 14, 28), fill="#7a4a2a")
    d.rectangle((18, 18, 23, 23), fill="#7fc4e0")
    d.rectangle((17, 4, 29, 8), fill="#4f9bff")
    d.line((23, 8, 23, 14), fill="#59616e", width=2)


icones = []
for desenhar in (i_forno, i_receita, i_fama, i_varanda, i_irrigacao, i_estufa):
    im, d = novo(32, 32)
    desenhar(d)
    icones.append(contornar(im))
bicicleta = Image.open(pasta / "bicicleta.png").convert("RGBA")
for im in (bicicleta, parada, *(tudo[t].crop((288, 192, 384, 256)) for t in CARROS)):
    im = im.crop(im.getbbox())
    im = im.resize((32, round(im.height * 32 / im.width)), Image.LANCZOS)
    q = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    q.paste(im, (0, (32 - im.height) // 2))
    icones.append(q)
for desenhar in (i_caixa, i_pedido, i_meta, i_perigo, i_dica, i_contador, i_lavadora, i_salao, i_cozinha, i_forno2, i_geladeira2, i_bunker_maior):
    im, d = novo(32, 32)
    desenhar(d)
    icones.append(contornar(im))
# A equipe e o rosto de cada um: rode arte_gente.py antes
gente = Image.open(pasta / "gente.png").convert("RGBA")
for quem in (17, 18, 19):
    q = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    q.paste(gente.crop((quem * 128, 0, quem * 128 + 32, 30)), (0, 2))
    icones.append(q)
im, d = novo(32, 32)
i_reforma(d)
icones.append(contornar(im))
folha = Image.new("RGBA", (32 * len(icones), 32), (0, 0, 0, 0))
for n, im in enumerate(icones):
    folha.paste(im, (n * 32, 0))
tudo["obras"] = folha

# --- o camburao da cena da prisao: 4 passos, virado para a direita ---

LETRAS = {"P": "111101111100100", "O": "111101101101111", "L": "100100100100111", "I": "111010010010111", "C": "111100100100111", "A": "111101111101101"}


def camburao(passo):
    im, d = novo(96, 64)
    branco, sombra, azul = "#ece9e0", "#bdb9ae", "#2f5fae"
    d.polygon([(60, 12), (72, 12), (80, 28), (91, 31), (93, 36), (93, 50), (60, 50)], fill=branco)
    d.polygon([(63, 16), (71, 16), (77, 28), (63, 28)], fill=VIDRO)
    d.line((66, 26, 70, 18), fill=BRILHO, width=2)
    d.rounded_rectangle((4, 9, 62, 50), 3, fill=branco)
    d.line((6, 10, 60, 10), fill="#ffffff")
    d.rectangle((4, 36, 93, 43), fill=azul)
    d.rectangle((4, 46, 93, 50), fill=sombra)
    d.line((61, 13, 61, 49), fill=sombra)
    d.rectangle((65, 32, 69, 33), fill=sombra)
    x = 33
    for letra in "POLICIA":
        for n, p in enumerate(LETRAS[letra]):
            if p == "1":
                d.point((x + n % 3, 37 + n // 3), fill="#ffffff")
        x += 4
    # a janela de tras e vazada, para ele aparecer atras da grade
    d.rectangle((12, 14, 37, 35), fill=sombra)
    d.rectangle((14, 16, 35, 33), fill=(0, 0, 0, 0))
    for x in (18, 23, 28, 33):
        d.rectangle((x - 1, 16, x, 33), fill="#4c5160")
    d.rectangle((48, 5, 56, 8), fill="#e2473a")
    d.rectangle((57, 5, 65, 8), fill="#4f7bff")
    d.rectangle((90, 36, 93, 40), fill="#ffe88a")
    d.rectangle((3, 36, 6, 40), fill="#e2473a")
    for x in (21, 77):
        d.pieslice((x - 12, 38, x + 12, 62), 180, 360, fill="#3a3d47")
        roda(d, x, 51, 9, passo)
    # o contorno nao pode fechar os vaos da grade
    limpo = im.copy()
    im = contornar(im)
    im.paste(limpo.crop((14, 16, 36, 34)), (14, 16))
    return im


tudo["camburao"] = Image.new("RGBA", (384, 64), (0, 0, 0, 0))
for passo in range(4):
    tudo["camburao"].paste(camburao(passo), (passo * 96, 0))

for nome, im in tudo.items():
    im.save(pasta / f"{nome}.png")
print(len(tudo), "desenhos de veiculos e obras")

if len(sys.argv) > 2:
    ver = Image.new("RGB", (520, 300), "#807c74")
    ver.paste(folha, (2, 2), folha)
    for lado in range(4):
        q = tudo["jogador_moto"].crop((0, lado * 56, 64, lado * 56 + 56))
        ver.paste(q, (lado * 70, 38), q)
        for n, tipo in enumerate(CARROS):
            q = tudo[tipo].crop((0, lado * 64, 96, lado * 64 + 64))
            ver.paste(q, (lado * 100, 98 + n * 66), q)
    ver.paste(parada, (290, 38), parada)
    ver.resize((ver.width * 2, ver.height * 2), Image.NEAREST).save(sys.argv[2])
