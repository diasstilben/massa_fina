"""Arte do Massa Fina em 32x32. Uso: python arte.py <pasta_arte> <atlas.json>"""
import json
import random
import sys
from pathlib import Path
from PIL import Image, ImageDraw

saida = Path(sys.argv[1])
random.seed(11)
T = 32
COLS = 16
ESCURO = "#241a1c"
quadros = []  # (nome, imagem, solido)


def novo(w=T, h=T, cor=(0, 0, 0, 0)):
    im = Image.new("RGBA", (w, h), cor)
    return im, ImageDraw.Draw(im)


def rgba(cor, a=255):
    cor = cor.lstrip("#")
    return tuple(int(cor[i:i + 2], 16) for i in (0, 2, 4)) + (a,)


def ruido(im, cor, n, a=255, caixa=None):
    x0, y0, x1, y1 = caixa or (0, 0, im.width - 1, im.height - 1)
    camada = Image.new("RGBA", im.size, (0, 0, 0, 0))
    for _ in range(n):
        camada.putpixel((random.randint(x0, x1), random.randint(y0, y1)), rgba(cor, a))
    im.alpha_composite(camada)


def mancha(im, cor, a, cx, cy, rx, ry):
    camada, d = novo(im.width, im.height)
    d.ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=rgba(cor, a))
    d.ellipse((cx - rx // 2 + 2, cy - ry // 2, cx + rx // 2 + 3, cy + ry // 2 + 1), fill=rgba(cor, a + 14))
    im.alpha_composite(camada)


def contornar(im, cor=ESCURO):
    fim = im.copy()
    for y in range(im.height):
        for x in range(im.width):
            if im.getpixel((x, y))[3]:
                continue
            for a, b in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if 0 <= a < im.width and 0 <= b < im.height and im.getpixel((a, b))[3] > 200:
                    fim.putpixel((x, y), rgba(cor))
                    break
    return fim


def guardar(nome, im, solido=False):
    """Objetos maiores que um quadro viram nome_coluna_linha."""
    w, h = im.width // T, im.height // T
    for j in range(h):
        for i in range(w):
            parte = im.crop((i * T, j * T, i * T + T, j * T + T))
            quadros.append((nome if w * h == 1 else f"{nome}_{i}_{j}", parte, solido))


# ---------- chao ----------
def piso_salao(sujeira):
    im, d = novo()
    for i in range(2):
        for j in range(2):
            base, luz, sombra = (("#c9ba93", "#d6c9a5", "#a99a76"), ("#ad7443", "#bb8350", "#8d5b34"))[(i + j) % 2]
            x, y = i * 16, j * 16
            d.rectangle((x, y, x + 15, y + 15), fill=base)
            d.line((x, y, x + 14, y), fill=luz)
            d.line((x, y, x, y + 14), fill=luz)
            d.line((x, y + 15, x + 15, y + 15), fill=sombra)
            d.line((x + 15, y, x + 15, y + 15), fill=sombra)
    ruido(im, "#6b4a30", 26, 60)
    if sujeira == 1:
        mancha(im, "#4a3324", 26, 12, 18, 10, 7)
    elif sujeira == 2:
        d = ImageDraw.Draw(im)
        d.line((18, 3, 22, 8, 21, 13, 25, 15), fill="#7d6547")
    elif sujeira == 3:
        mancha(im, "#4a3324", 22, 22, 9, 8, 6)
        ruido(im, "#efe6cc", 6, 120)
    return im


def piso_cozinha(v):
    im, d = novo(cor=rgba("#868d84"))
    ruido(im, "#767d75", 90, 130)
    ruido(im, "#99a096", 60, 120)
    for y in range(T):
        for x in range(T):
            if (x + y) % 16 == 0 or (x - y) % 16 == 0:
                im.putpixel((x, y), rgba("#646b64"))
            elif (x + y) % 16 == 1:
                im.putpixel((x, y), rgba("#9ba297"))
    if v == 1:
        mancha(im, "#3c4038", 28, 18, 14, 11, 8)
    elif v == 2:
        d.line((6, 20, 11, 23, 14, 28), fill="#5a605a")
    return im


def piso_fundos(v):
    im, d = novo(cor=rgba("#5b514a"))
    ruido(im, "#4c433d", 150, 170)
    ruido(im, "#6c6158", 90, 170)
    if v == 1:
        mancha(im, "#2b2421", 40, 14, 17, 12, 8)
    elif v == 2:
        d.line((3, 12, 9, 14, 13, 20, 20, 21, 24, 27), fill="#3c3430")
        d.line((13, 20, 11, 26), fill="#3c3430")
    elif v == 3:
        for x, y in ((8, 9), (11, 11), (22, 20)):
            d.rectangle((x, y, x + 2, y + 1), fill="#8a7d70")
            d.point((x + 2, y + 1), fill="#3c3430")
    return im


def grama(v):
    im, d = novo(cor=rgba("#47702f"))
    ruido(im, "#3b5f28", 170, 190)
    ruido(im, "#578439", 130, 190)
    for _ in range(9):
        x, y = random.randint(2, 29), random.randint(4, 29)
        d.line((x, y, x - 1, y - 3), fill="#6b9a45")
        d.line((x + 1, y, x + 2, y - 2), fill="#325222")
    if v == 1:
        for x, y in ((8, 9), (22, 21)):
            d.point([(x, y - 1), (x - 1, y), (x + 1, y), (x, y + 1)], fill="#e9e2c4")
            d.point((x, y), fill="#dba92f")
    elif v == 2:
        mancha(im, "#6b5a34", 60, 16, 16, 10, 6)
    return im


def calcada(v):
    im, d = novo(cor=rgba("#8e8a80"))
    ruido(im, "#7c786f", 120, 170)
    ruido(im, "#a19d92", 80, 170)
    for x, y in ((0, 0), (16, 0), (0, 16), (16, 16)):
        d.line((x, y, x + 15, y), fill="#a8a499")
        d.line((x, y + 15, x + 15, y + 15), fill="#66625b")
        d.line((x + 15, y, x + 15, y + 15), fill="#66625b")
    if v == 1:
        d.line((4, 3, 7, 8, 6, 13), fill="#5e5a54")
        d.line((20, 30, 21, 27), fill="#578439")
        d.line((22, 30, 24, 28), fill="#47702f")
    return im


def rua(faixa):
    im, d = novo(cor=rgba("#46444a"))
    ruido(im, "#3a383e", 170, 200)
    ruido(im, "#57555c", 110, 200)
    if faixa == "meio_fio":
        d.rectangle((0, 0, 31, 5), fill="#a8a499")
        d.line((0, 0, 31, 0), fill="#c4c0b4")
        d.rectangle((0, 6, 31, 7), fill="#2c2a2f")
        d.line((31, 0, 31, 5), fill="#7c786f")
    elif faixa == "linha":
        d.rectangle((5, 13, 25, 16), fill="#b99a43")
        ruido(im, "#46444a", 26, 220, (5, 13, 25, 16))
    return im


for v in range(4):
    guardar(f"salao{v}", piso_salao(v))
for v in range(3):
    guardar(f"cozinha{v}", piso_cozinha(v))
for v in range(4):
    guardar(f"fundos{v}", piso_fundos(v))
for v in range(3):
    guardar(f"grama{v}", grama(v))
for v in range(2):
    guardar(f"calcada{v}", calcada(v))
guardar("meio_fio", rua("meio_fio"))
guardar("rua", rua("linha"))


# ---------- sombras ----------
def sombra(cima, lado):
    im, _ = novo()
    for y in range(T):
        for x in range(T):
            a = max(135 - y * 10 if cima else 0, 105 - x * 10 if lado else 0, 0)
            if cima and lado:
                a = max(a, 0)
            im.putpixel((x, y), (18, 11, 14, a))
    return im


guardar("sombra_c", sombra(True, False))
guardar("sombra_l", sombra(False, True))
guardar("sombra_cl", sombra(True, True))


# ---------- paredes ----------
def topo(m):
    """Topo da parede visto de cima. Bits: 1 cima, 2 baixo, 4 esquerda, 8 direita ligados a outro topo."""
    im, d = novo(cor=rgba("#7b7068"))
    ruido(im, "#6a6059", 130, 200)
    ruido(im, "#8b8077", 80, 200)
    B = 8
    creme, luz, junta, sombra_ = "#c6b28e", "#dccba8", "#8c7857", "#5b514b"
    if not m & 4:
        d.rectangle((0, 0, B, 31), fill=creme)
        d.line((1, 0, 1, 31), fill=luz)
        d.line((B + 1, 0, B + 1, 31), fill=sombra_)
        for y in (9, 25):
            d.line((1, y, B, y), fill=junta)
    if not m & 8:
        d.rectangle((31 - B, 0, 31, 31), fill=creme)
        d.line((31 - B, 0, 31 - B, 31), fill=luz)
        d.line((30 - B, 0, 30 - B, 31), fill=sombra_)
        for y in (5, 21):
            d.line((31 - B, y, 30, y), fill=junta)
    if not m & 1:
        d.rectangle((0, 0, 31, B), fill=creme)
        d.line((0, 1, 31, 1), fill=luz)
        d.line((0 if m & 4 else B, B + 1, 31 if m & 8 else 31 - B, B + 1), fill=sombra_)
        for x in (7, 23):
            d.line((x, 1, x, B), fill=junta)
    if not m & 2:
        d.rectangle((0, 31 - B, 31, 31), fill=creme)
        d.line((0, 31 - B, 31, 31 - B), fill=luz)
        d.line((0 if m & 4 else B, 30 - B, 31 if m & 8 else 31 - B, 30 - B), fill=sombra_)
        for x in (11, 27):
            d.line((x, 31 - B, x, 30), fill=junta)
    ruido(im, "#8c7857", 14, 110)
    if not m & 4:
        d.line((0, 0, 0, 31), fill=ESCURO)
    if not m & 8:
        d.line((31, 0, 31, 31), fill=ESCURO)
    if not m & 1:
        d.line((0, 0, 31, 0), fill=ESCURO)
    if not m & 2:
        d.line((0, 31, 31, 31), fill=ESCURO)
    return im


def frente(esq, dir_):
    im, d = novo(cor=rgba("#5c4337"))
    for linha in range(4):
        y = 1 + linha * 7
        for i in range(-1, 3):
            x = i * 13 + (6 if linha % 2 else 0)
            cor = random.choice(("#99705a", "#8d6551", "#a37a62", "#936a57"))
            d.rectangle((x, y, x + 11, y + 5), fill=cor)
            d.line((x, y, x + 11, y), fill="#b58b71")
            d.line((x, y + 5, x + 11, y + 5), fill="#75503f")
    ruido(im, "#5c4337", 20, 130)
    d.rectangle((0, 28, 31, 31), fill="#4a3730")
    d.line((0, 28, 31, 28), fill="#6d5347")
    veu, dv = novo()
    for y in range(6):
        dv.line((0, y, 31, y), fill=(18, 11, 14, 110 - y * 18))
    im.alpha_composite(veu)
    d.line((0, 31, 31, 31), fill=ESCURO)
    if esq:
        d.line((0, 0, 0, 31), fill=ESCURO)
    if dir_:
        d.line((31, 0, 31, 31), fill=ESCURO)
    return im


for m in range(16):
    guardar(f"topo{m}", topo(m), True)
for e in (0, 1):
    for r in (0, 1):
        guardar(f"frente{e}{r}", frente(e, r), True)


# ---------- moveis ----------
def balcao(caixa):
    im, d = novo()
    d.rectangle((0, 2, 31, 18), fill="#a3713f")
    for y in (6, 11, 15):
        d.line((0, y, 31, y), fill="#946335")
    d.line((0, 3, 31, 3), fill="#c79558")
    d.rectangle((0, 19, 31, 30), fill="#6a4229")
    d.line((0, 19, 31, 19), fill="#472b1c")
    for x in (2, 17):
        d.rectangle((x, 21, x + 12, 28), fill="#7c5033", outline="#50311f")
    d.line((0, 2, 31, 2), fill=ESCURO)
    d.line((0, 31, 31, 31), fill=ESCURO)
    if caixa:
        d.rectangle((5, 1, 26, 17), fill="#3d4148", outline=ESCURO)
        d.rectangle((6, 2, 25, 3), fill="#5b616b")
        d.rectangle((8, 4, 23, 8), fill="#1f3a2c")
        d.line((16, 6, 21, 6), fill="#7fe08d")
        for x in range(8, 23, 4):
            for y in (11, 14):
                d.rectangle((x, y, x + 2, y + 1), fill="#d3d0c5")
        d.rectangle((23, 11, 24, 15), fill="#b3443a")
    return im


guardar("balcao", balcao(False), True)
guardar("caixa", balcao(True), True)

# forno a lenha 3x2, com a chamine por cima da parede
im, d = novo(96, 64)
d.rectangle((38, 0, 57, 20), fill="#6d6a68")
d.rectangle((40, 0, 43, 20), fill="#8d8a87")
d.rectangle((53, 0, 57, 20), fill="#4e4b4a")
d.rectangle((36, 6, 59, 9), fill="#5b5856")
d.rounded_rectangle((3, 14, 92, 61), 16, fill="#8f5a43")
for linha, y in enumerate(range(18, 60, 7)):
    for x in range(6 + (linha % 2) * 6, 88, 13):
        d.rectangle((x, y, x + 10, y + 4), fill=random.choice(("#a5694d", "#9a6047", "#b07556")))
        d.line((x, y, x + 10, y), fill="#c08665")
d.arc((4, 15, 91, 62), 200, 340, fill="#cc9571")
d.pieslice((25, 24, 70, 78), 180, 360, fill="#c9b18a")
d.pieslice((30, 29, 65, 77), 180, 360, fill="#1a1012")
d.rectangle((30, 52, 65, 58), fill="#1a1012")
d.rectangle((25, 51, 29, 58), fill="#c9b18a")
d.rectangle((66, 51, 70, 58), fill="#c9b18a")
d.polygon([(34, 58), (37, 46), (41, 52), (46, 36), (51, 50), (55, 42), (58, 50), (61, 58)], fill="#d9531e")
d.polygon([(38, 58), (41, 51), (46, 43), (51, 53), (55, 49), (57, 58)], fill="#f59a2c")
d.polygon([(43, 58), (46, 50), (50, 56), (53, 58)], fill="#ffe27a")
d.rectangle((36, 56, 59, 58), fill="#5a3620")
d.rectangle((18, 58, 77, 61), fill="#7d7672")
d.line((18, 58, 77, 58), fill="#a19a94")
guardar("forno", contornar(im), True)

# geladeira 1x2
im, d = novo(32, 64)
d.rounded_rectangle((3, 14, 28, 61), 3, fill="#b9c0bf")
d.rectangle((5, 15, 26, 20), fill="#d8dedc")
d.rectangle((23, 21, 27, 60), fill="#949c9b")
d.line((4, 35, 27, 35), fill="#5f6766")
d.line((4, 36, 27, 36), fill="#d8dedc")
d.rectangle((20, 26, 21, 32), fill="#4c5352")
d.rectangle((20, 40, 21, 50), fill="#4c5352")
d.rectangle((8, 40, 13, 45), fill="#e8d25a")
d.point((10, 42), fill="#8c7a24")
ruido(im, "#8b6a4c", 10, 130, (6, 50, 21, 59))
guardar("geladeira", contornar(im), True)

# bancada de preparo
im, d = novo()
d.rectangle((1, 3, 30, 19), fill="#aab0ae")
d.line((1, 4, 30, 4), fill="#d6dbd8")
d.rectangle((1, 20, 30, 29), fill="#6b7271")
d.rectangle((4, 22, 27, 28), fill="#4b5150")
d.ellipse((4, 6, 18, 17), fill="#e2cc98", outline="#a98d58")
d.ellipse((7, 8, 13, 12), fill="#f0dfb4")
for x, y in ((22, 7), (25, 11), (21, 13)):
    d.ellipse((x, y, x + 4, y + 4), fill="#b8382c", outline="#74201b")
    d.point((x + 1, y + 1), fill="#ef8a72")
guardar("bancada", contornar(im), True)

# mesa com toalha xadrez e uma pizza
im, d = novo()
d.rounded_rectangle((1, 3, 30, 27), 4, fill="#d9d2be")
for x in range(3, 26, 6):
    for y in range(5, 26, 6):
        d.rectangle((x, y, x + 2, y + 2), fill="#a83a32")
        d.rectangle((x + 3, y + 3, min(x + 5, 29), min(y + 5, 26)), fill="#c98579")
d.rectangle((2, 24, 29, 28), fill="#a79f8b")
d.ellipse((8, 7, 23, 21), fill="#b9b4a8", outline="#6f6a60")
d.ellipse((10, 8, 21, 19), fill="#b87a35")
d.ellipse((11, 9, 20, 18), fill="#e3b04b")
for x, y in ((13, 11), (17, 12), (14, 15)):
    d.rectangle((x, y, x + 1, y + 1), fill="#a83a32")
guardar("mesa", contornar(im), True)

# cadeira virada para a direita e o espelho dela
im, d = novo()
d.rectangle((10, 9, 26, 25), fill="#3f6f7a")
d.rectangle((11, 10, 25, 12), fill="#5b929d")
d.rectangle((12, 21, 25, 24), fill="#2f5660")
d.rounded_rectangle((5, 6, 11, 27), 2, fill="#4d8390")
d.line((6, 8, 6, 25), fill="#7ab0ba")
d.rectangle((12, 26, 13, 28), fill="#2a3338")
d.rectangle((24, 26, 25, 28), fill="#2a3338")
cad = contornar(im)
guardar("cadeira_e", cad, True)
guardar("cadeira_d", cad.transpose(Image.FLIP_LEFT_RIGHT), True)

# caixote
im, d = novo()
d.rectangle((2, 4, 29, 29), fill="#96693c")
for y in (4, 12, 20):
    d.rectangle((3, y + 1, 28, y + 6), fill="#ab7c49")
    d.line((3, y + 1, 28, y + 1), fill="#c89a62")
    d.line((3, y + 7, 28, y + 7), fill="#5f3f22")
for x in (3, 25):
    d.rectangle((x, 5, x + 3, 28), fill="#835831")
    for y in (8, 16, 24):
        d.point((x + 1, y), fill="#d9d3c4")
guardar("caixote", contornar(im), True)


# canteiro 2x2: planta inventada, verde-agua com pontas rosa
def folha(d, cx, cy, tam, cor, luz):
    for dx, dy in ((0, -1), (-.75, -.75), (.75, -.75), (-1, -.15), (1, -.15), (-.7, .45), (.7, .45)):
        px, py = cx + dx * tam, cy + dy * tam
        nx, ny = -dy * tam * .18, dx * tam * .18
        mx, my = cx + dx * tam * .55, cy + dy * tam * .55
        d.polygon([(cx, cy), (mx + nx, my + ny), (px, py), (mx - nx, my - ny)], fill=cor)
        d.line((cx, cy, mx, my), fill=luz)
        d.point((round(px), round(py)), fill="#f278b4")


im, d = novo(64, 64)
d.rectangle((2, 42, 61, 60), fill="#7b5030")
d.rectangle((4, 43, 59, 50), fill="#33211a")
for x in range(6, 58, 5):
    d.point((x, 45 + x % 3), fill="#5a3d2c")
d.line((3, 51, 60, 51), fill="#a8754a")
d.line((3, 56, 60, 56), fill="#5a3822")
for cx in (13, 32, 51):
    d.line((cx, 47, cx, 26), fill="#2c6b57")
    folha(d, cx - 4, 39, 8, "#2a8a75", "#48b89c")
    folha(d, cx + 4, 37, 8, "#2a8a75", "#48b89c")
    folha(d, cx, 27, 10, "#37a58b", "#74dcc0")
guardar("canteiro", contornar(im), True)

# porta de vidro da rua, 2x1
im, d = novo(64, 32)
d.rectangle((0, 0, 63, 31), fill="#3f5a45")
for x in (3, 34):
    d.rectangle((x, 3, x + 26, 28), fill="#6fa3ad")
    d.polygon([(x + 4, 28), (x + 16, 3), (x + 22, 3), (x + 10, 28)], fill="#9accd2")
    d.rectangle((x, 3, x + 26, 28), outline="#283b2d")
d.rectangle((27, 13, 28, 20), fill="#d8b34c")
d.rectangle((35, 13, 36, 20), fill="#d8b34c")
d.line((0, 31, 63, 31), fill=ESCURO)
guardar("entrada", im, True)

# toldo listrado da fachada, 4x1
im, d = novo(128, 32)
for i in range(16):
    x = i * 8
    cor, esc = (("#b23a31", "#8b2a25"), ("#dcd3bd", "#b3a98f"), ("#3f7a47", "#2e5b35"), ("#dcd3bd", "#b3a98f"))[i % 4]
    d.rectangle((x, 0, x + 7, 10), fill=cor)
    d.rectangle((x, 11, x + 7, 13), fill=esc)
    d.pieslice((x, 9, x + 7, 17), 0, 180, fill=esc)
d.line((0, 0, 127, 0), fill="#efe8d6")
guardar("toldo", contornar(im))

# vaso, moita, prateleira e quadro do cardapio
im, d = novo()
for x, y, r, c in ((16, 11, 9, "#2f5f30"), (11, 13, 6, "#3b7539"), (21, 12, 6, "#3b7539"), (16, 7, 6, "#4d8f45"), (13, 8, 3, "#6bb05c")):
    d.ellipse((x - r, y - r + 1, x + r, y + r), fill=c)
d.polygon([(9, 19), (23, 19), (21, 29), (11, 29)], fill="#a5553a")
d.rectangle((8, 18, 24, 20), fill="#c26f4e")
d.line((20, 21, 19, 28), fill="#7a3a28")
guardar("vaso", contornar(im), True)

im, d = novo()
for _ in range(16):
    x, y, r = random.randint(8, 23), random.randint(9, 22), random.randint(4, 7)
    d.ellipse((x - r, y - r, x + r, y + r), fill=random.choice(("#2c5426", "#356430", "#41763a")))
for _ in range(26):
    x, y = random.randint(5, 26), random.randint(4, 20)
    if im.getpixel((x, y))[3]:
        d.line((x, y, x + 1, y - 1), fill=random.choice(("#5f9a4b", "#78b15c")))
guardar("moita", contornar(im, "#1b2a18"), True)

im, d = novo()
d.rectangle((2, 17, 29, 20), fill="#8a5c34")
d.line((2, 17, 29, 17), fill="#b98650")
for x, c, l in ((4, "#a83a32", "#d8685a"), (12, "#c9b18a", "#e6d5b3"), (20, "#4d7f49", "#76ab6d")):
    d.rectangle((x, 8, x + 6, 16), fill=c)
    d.line((x + 1, 9, x + 1, 15), fill=l)
    d.rectangle((x + 1, 6, x + 5, 7), fill="#8f9391")
guardar("prateleira", contornar(im))

im, d = novo()
d.rectangle((3, 5, 28, 25), fill="#7b5030")
d.rectangle((5, 7, 26, 23), fill="#26352d")
for y, w in ((10, 14), (14, 10), (18, 12)):
    d.line((8, y, 8 + w, y), fill="#d5dccb")
d.ellipse((20, 15, 25, 20), fill="#e3b04b", outline="#b87a35")
guardar("quadro", contornar(im))

# ---------- quarteirao ----------
guardar("asfalto", rua(""))

im = grama(0)
terra, d = novo(cor=rgba("#7d6743"))
ruido(terra, "#6b5736", 170, 190)
ruido(terra, "#91794f", 110, 190)
for x, y in ((7, 8), (20, 17), (12, 26)):
    d = ImageDraw.Draw(terra)
    d.rectangle((x, y, x + 2, y + 1), fill="#a39274")
guardar("terra", terra)


def telhado(m):
    im, d = novo(cor=rgba("#8a4f38"))
    for linha, y in enumerate(range(0, 32, 8)):
        d.rectangle((0, y + 6, 31, y + 7), fill="#5e3426")
        for x in range(-4 + (linha % 2) * 4, 32, 8):
            d.rectangle((x + 1, y, x + 5, y + 5), fill=random.choice(("#9c5b41", "#a4634a", "#945439")))
            d.line((x + 2, y, x + 2, y + 4), fill="#b8775a")
            d.line((x + 7, y, x + 7, y + 6), fill="#6f3f2d")
    ruido(im, "#5e3426", 16, 120)
    for bit, linha, luz in ((1, (0, 0, 31, 0), (0, 1, 31, 1)), (2, (0, 31, 31, 31), None), (4, (0, 0, 0, 31), (1, 0, 1, 31)), (8, (31, 0, 31, 31), None)):
        if not m & bit:
            if luz:
                d.line(luz, fill="#c88b6d")
            d.line(linha, fill=ESCURO)
    return im


for m in range(16):
    guardar(f"telhado{m}", telhado(m), True)


def casa(tipo, base, claro, esc):
    im, d = novo(cor=rgba(base))
    ruido(im, esc, 40, 110)
    ruido(im, claro, 30, 130)
    d.rectangle((0, 25, 31, 31), fill=esc)
    d.line((0, 31, 31, 31), fill=ESCURO)
    if tipo == "janela":
        d.rectangle((5, 6, 26, 21), fill="#d9d2be", outline=ESCURO)
        d.rectangle((8, 8, 23, 19), fill="#33464f")
        d.line((15, 8, 15, 19), fill="#d9d2be")
        d.line((10, 17, 14, 9), fill="#6fa3ad")
        for x in range(9, 24, 4):
            d.line((x, 8, x, 19), fill="#22282b")
    elif tipo == "porta":
        d.rectangle((7, 3, 24, 31), fill="#6a4229", outline=ESCURO)
        d.rectangle((10, 6, 21, 15), fill="#7c5033", outline="#50311f")
        d.rectangle((10, 18, 21, 28), fill="#7c5033", outline="#50311f")
        d.rectangle((20, 16, 21, 17), fill="#d8b34c")
    elif tipo == "loja":
        for y in range(3, 31, 4):
            d.rectangle((0, y, 31, y + 3), fill="#8f9493")
            d.line((0, y, 31, y), fill="#b2b7b5")
            d.line((0, y + 3, 31, y + 3), fill="#626766")
        d.line((0, 31, 31, 31), fill=ESCURO)
    veu, dv = novo()
    for y in range(5):
        dv.line((0, y, 31, y), fill=(18, 11, 14, 110 - y * 20))
    im.alpha_composite(veu)
    return im


for letra, cores in (("a", ("#7f9a78", "#93ad8a", "#5f775a")), ("b", ("#7d93a6", "#93a8b9", "#5c7082"))):
    for tipo in ("lisa", "janela", "porta", "loja"):
        guardar(f"casa_{letra}_{tipo}", casa(tipo, *cores), True)

# cerca de madeira
im, d = novo()
for y in (12, 21):
    d.rectangle((0, y, 31, y + 2), fill="#6a4a2e")
for x in range(1, 32, 8):
    d.polygon([(x, 8), (x + 2, 5), (x + 3, 5), (x + 5, 8), (x + 5, 28), (x, 28)], fill="#8d6640")
    d.line((x + 1, 8, x + 1, 27), fill="#ab8055")
    d.line((x + 5, 9, x + 5, 28), fill="#5a3d25")
guardar("cerca", contornar(im), True)

# lixeira
im, d = novo()
d.rounded_rectangle((7, 8, 24, 29), 2, fill="#4c5a52")
d.rectangle((9, 12, 11, 27), fill="#66776d")
d.rectangle((21, 12, 23, 28), fill="#36413b")
d.rounded_rectangle((5, 5, 26, 11), 2, fill="#5f7167")
d.line((6, 6, 25, 6), fill="#8a9c91")
guardar("lixeira", contornar(im), True)

# arvore 2x2
im, d = novo(64, 64)
d.ellipse((12, 46, 58, 63), fill=(18, 11, 14, 90))
d.rectangle((27, 40, 36, 58), fill="#5e4128")
d.line((28, 40, 28, 57), fill="#7f5c3b")
copa, dc = novo(64, 64)
pontos = [(32, 24, 19), (19, 28, 13), (45, 29, 13), (25, 15, 12), (40, 15, 12), (32, 36, 12)]
for x, y, r in pontos:
    dc.ellipse((x - r, y - r, x + r, y + r), fill="#2f5a2a")
for x, y, r in pontos:
    dc.ellipse((x - r + 1, y - r, x + r - 5, y + r - 6), fill="#3e7033")
for x, y, r in ((26, 15, 9), (38, 13, 7), (18, 24, 7), (42, 25, 7)):
    dc.ellipse((x - r, y - r, x + r, y + r), fill="#50863f")
for _ in range(110):
    x, y = random.randint(6, 57), random.randint(4, 46)
    if copa.getpixel((x, y))[3]:
        dc.line((x, y, x + 2, y - 1), fill=random.choice(("#6ba251", "#28501f", "#5b9446", "#336029")))
im.alpha_composite(contornar(copa, "#1b2a18"))
guardar("arvore", im, True)


# carro de lado 3x2, e uma moto com bau de entrega 2x1
def carro(cor, luz, esc):
    im, d = novo(96, 64)
    d.rounded_rectangle((26, 12, 72, 40), 9, fill=esc)
    d.rounded_rectangle((26, 11, 70, 34), 9, fill=cor)
    d.rounded_rectangle((30, 20, 47, 34), 3, fill="#2c3d45")
    d.rounded_rectangle((50, 20, 68, 34), 3, fill="#2c3d45")
    d.line((33, 32, 41, 21), fill="#6fa3ad", width=2)
    d.line((54, 32, 62, 21), fill="#6fa3ad", width=2)
    d.rounded_rectangle((4, 30, 91, 50), 7, fill=cor)
    d.line((9, 31, 86, 31), fill=luz)
    d.rectangle((5, 43, 90, 49), fill=esc)
    d.line((48, 32, 48, 46), fill=esc)
    d.rectangle((41, 36, 45, 37), fill="#c9ccca")
    d.rectangle((64, 36, 68, 37), fill="#c9ccca")
    d.rectangle((4, 35, 7, 39), fill="#f3dd8f")
    d.rectangle((88, 35, 91, 39), fill="#c8423a")
    for x in (14, 66):
        d.ellipse((x, 40, x + 17, 57), fill="#201c1f")
        d.ellipse((x + 4, 44, x + 13, 53), fill="#9a9d9b")
        d.ellipse((x + 7, 47, x + 10, 50), fill="#4c5150")
    fim, ds = novo(96, 64)
    ds.ellipse((3, 44, 94, 62), fill=(12, 8, 10, 110))
    fim.alpha_composite(contornar(im))
    return fim


guardar("carro_a", carro("#4f7f8c", "#7fb0ba", "#365a65"), True)
guardar("carro_b", carro("#b59a4a", "#d9c178", "#846e30"), True)

im, d = novo(64, 32)
for x in (12, 39):
    d.ellipse((x, 17, x + 12, 29), fill="#201c1f")
    d.ellipse((x + 4, 21, x + 8, 25), fill="#9a9d9b")
d.rectangle((20, 17, 40, 22), fill="#b8382c")
d.polygon([(40, 21), (45, 6), (48, 6), (48, 21)], fill="#8a2822")
d.line((43, 5, 50, 5), fill="#4a4e51", width=2)
d.rectangle((26, 13, 38, 16), fill="#2b2224")
d.rectangle((9, 3, 25, 16), fill="#b8382c")
d.line((9, 3, 25, 3), fill="#d8685a")
d.rectangle((12, 6, 22, 13), fill="#e9e5da")
d.polygon([(14, 7), (20, 7), (17, 12)], fill="#e3b04b")
guardar("moto", contornar(im), True)

exec((Path(__file__).parent / 'arte_extra.py').read_text(encoding='utf-8'))

# cor de cada quadro no minimapa
CORES = (("faixa", "#a5a196"), ("madeira", "#7a5836"), ("dp", "#66707c"), ("azulejo", "#8fa9ab"), ("fonte", "#5a9db3"), ("topo", "#d3c6a6"), ("frente", "#d3c6a6"), ("telhado", "#7a5648"), ("casa", "#5b4238"),
         ("salao", "#7d6650"), ("cozinha", "#5f6b68"), ("fundos", "#57475f"), ("grama", "#3f5f30"),
         ("terra", "#6d5a3c"), ("calcada", "#807c74"), ("meio_fio", "#3f3d43"), ("rua", "#3f3d43"),
         ("asfalto", "#3f3d43"), ("arvore", "#2c4a24"), ("moita", "#2c4a24"), ("cerca", "#7b5a39"),
         ("canteiro", "#48b89c"), ("forno", "#d9531e"), ("entrada", "#9accd2"))


def cor_mapa(nome):
    return next((c for p, c in CORES if nome.startswith(p)), "#a08f78")


# ---------- atlas ----------
linhas = -(-len(quadros) // COLS)
atlas = Image.new("RGBA", (COLS * T, linhas * T), (0, 0, 0, 0))
indice = {}
for n, (nome, im, solido) in enumerate(quadros):
    c, l = n % COLS, n // COLS
    atlas.paste(im, (c * T, l * T))
    indice[nome] = [c, l, solido, cor_mapa(nome)]
atlas.save(saida / "tiles.png")
Path(sys.argv[2]).write_text(json.dumps(indice))

# ---------- porta dos fundos: 0 fechada, 1 aberta ----------
f, d = novo()
d.rectangle((10, 0, 21, 31), fill="#6a6f72")
d.rectangle((11, 0, 13, 31), fill="#8e9497")
d.rectangle((19, 0, 21, 31), fill="#4a4e51")
for y in (5, 15, 25):
    d.line((11, y, 20, y), fill="#4a4e51")
d.rectangle((14, 17, 18, 21), fill="#d8b34c", outline="#6e5719")
d.line((9, 0, 9, 31), fill=ESCURO)
d.line((22, 0, 22, 31), fill=ESCURO)
a, d = novo()
d.rectangle((1, 0, 30, 6), fill="#6a6f72")
d.line((1, 1, 30, 1), fill="#8e9497")
d.rectangle((1, 5, 30, 6), fill="#4a4e51")
d.rectangle((4, 2, 6, 4), fill="#d8b34c")
porta = Image.new("RGBA", (64, 32), (0, 0, 0, 0))
porta.paste(f, (0, 0))
porta.paste(contornar(a), (32, 0))
porta.save(saida / "porta.png")

# ---------- pizzaiolo: cabecudo, 32x44 ----------
PELE, PELE_S, CAB = "#d99a70", "#b87750", "#3a2620"
BRANCO, BRANCO_S, VERM, VERM_S = "#e9e5da", "#b9b3a6", "#b8382c", "#8a2822"
CALCA, CALCA_S, SAP = "#46506a", "#333b50", "#2b2224"


# camisa e sombra, calca e sombra, sapato, mao
ROUPAS = {
    "pizzaria": (BRANCO, BRANCO_S, CALCA, CALCA_S, SAP, PELE),
    "casa": ("#3f8f5a", "#2c6b42", "#c2a572", "#957c50", "#3f86b8", PELE),
    "bunker": ("#f2c52e", "#c4921c", "#f2c52e", "#c4921c", "#3b4048", "#2f6fb5"),
}


def boneco(lado, passo, roupa):
    camisa, camisa_s, calca, calca_s, sap, mao = ROUPAS[roupa]
    im, d = novo(32, 44)
    b = 1 if passo in (1, 3) else 0
    e = 2 if passo == 1 else 0
    r = 2 if passo == 3 else 0
    if lado == "lado":
        a = 3 if passo in (1, 3) else 0
        d.rectangle((12 - a, 33, 16 - a, 38), fill=calca_s)
        d.rectangle((11 - a, 38, 17 - a, 40), fill=sap)
        d.rectangle((15 + a, 33, 19 + a, 38), fill=calca)
        d.rectangle((15 + a, 38, 21 + a, 40), fill=sap)
        if roupa == "casa":  # bermuda: a canela aparece
            d.rectangle((12 - a, 36, 16 - a, 38), fill=PELE_S)
            d.rectangle((15 + a, 36, 19 + a, 38), fill=PELE)
        d.rounded_rectangle((10, 23 - b, 22, 35 - b), 3, fill=camisa)
        d.rectangle((10, 26 - b, 12, 34 - b), fill=camisa_s)
        if roupa == "pizzaria":
            d.rectangle((17, 25 - b, 22, 36 - b), fill=VERM)
            d.line((17, 25 - b, 17, 36 - b), fill=VERM_S)
        elif roupa == "casa":
            d.rectangle((10, 28 - b, 22, 29 - b), fill="#f2d64a")
        else:
            d.line((19, 26 - b, 19, 34 - b), fill=camisa_s)
        bx = {0: 0, 1: 2, 2: 0, 3: -2}[passo]
        d.rounded_rectangle((13 + bx, 25 - b, 17 + bx, 32 - b), 2, fill=camisa, outline=camisa_s)
        d.rectangle((14 + bx, 32 - b, 17 + bx, 34 - b), fill=mao)
    else:
        d.rectangle((10, 33, 14, 38 - e), fill=calca)
        d.rectangle((17, 33, 21, 38 - r), fill=calca_s)
        if roupa == "casa":
            d.rectangle((10, 36 - e, 14, 38 - e), fill=PELE)
            d.rectangle((17, 36 - r, 21, 38 - r), fill=PELE_S)
        d.rectangle((9, 38 - e, 14, 40 - e), fill=sap)
        d.rectangle((17, 38 - r, 22, 40 - r), fill=sap)
        d.rounded_rectangle((8, 23 - b, 23, 35 - b), 3, fill=camisa)
        d.rectangle((21, 26 - b, 23, 34 - b), fill=camisa_s)
        for x, s in ((5, r), (23, e)):
            d.rounded_rectangle((x, 25 - b, x + 3, 32 - b - s // 2), 1, fill=camisa if x == 5 else camisa_s)
            d.rectangle((x, 32 - b - s // 2, x + 3, 34 - b - s // 2), fill=mao)
        if roupa == "casa":
            d.rectangle((8, 28 - b, 23, 29 - b), fill="#f2d64a")
        elif roupa == "bunker":
            d.line((15, 26 - b, 15, 34 - b), fill=camisa_s)
            d.rectangle((8, 31 - b, 23, 31 - b), fill=camisa_s)
        elif lado == "baixo":
            d.rectangle((11, 26 - b, 20, 36 - b), fill=VERM)
            d.rectangle((19, 26 - b, 20, 36 - b), fill=VERM_S)
            d.line((11, 26 - b, 18, 26 - b), fill="#d8685a")
            d.rectangle((13, 30 - b, 17, 33 - b), outline=VERM_S)
        else:
            d.rectangle((8, 29 - b, 23, 30 - b), fill=VERM)
            d.rectangle((14, 29 - b, 17, 33 - b), fill=VERM_S)
    if roupa == "bunker":
        capuz(d, lado, b, camisa, camisa_s)
    else:
        cabeca(d, lado, b, roupa == "pizzaria")
    im = contornar(im)
    fim, ds = novo(32, 44)
    ds.ellipse((5, 36, 27, 43), fill=(12, 8, 10, 95))
    fim.alpha_composite(im)
    return fim


def capuz(d, lado, b, cor, sombra):
    """Macacao fechado, com visor e mascara de dois filtros."""
    vidro, brilho, mascara, filtro = "#2c3d45", "#8fd0dc", "#59616e", "#9aa4ae"
    d.rounded_rectangle((6, 4 - b, 25, 25 - b), 7, fill=cor)
    d.line((10, 5 - b, 20, 5 - b), fill="#ffe27a")
    if lado == "baixo":
        d.rectangle((23, 9 - b, 25, 21 - b), fill=sombra)
        d.rounded_rectangle((9, 11 - b, 22, 17 - b), 2, fill=vidro)
        d.line((11, 15 - b, 14, 12 - b), fill=brilho)
        d.rounded_rectangle((12, 17 - b, 19, 23 - b), 2, fill=mascara)
        for x in (8, 18):
            d.ellipse((x, 18 - b, x + 5, 23 - b), fill=filtro)
            d.point((x + 2, 20 - b), fill=mascara)
    elif lado == "cima":
        d.line((15, 6 - b, 15, 23 - b), fill=sombra)
        d.rectangle((10, 23 - b, 21, 24 - b), fill=sombra)
    else:
        d.rectangle((6, 10 - b, 9, 22 - b), fill=sombra)
        d.rounded_rectangle((17, 11 - b, 25, 17 - b), 2, fill=vidro)
        d.line((19, 15 - b, 21, 12 - b), fill=brilho)
        d.rounded_rectangle((20, 17 - b, 27, 23 - b), 2, fill=mascara)
        d.ellipse((18, 18 - b, 23, 23 - b), fill=filtro)


def cabeca(d, lado, b, com_chapeu):
    d.rounded_rectangle((6, 9 - b, 25, 25 - b), 6, fill=PELE)
    if lado == "baixo":
        d.rectangle((22, 13 - b, 24, 22 - b), fill=PELE_S)
        d.rectangle((6, 11 - b, 7, 17 - b), fill=CAB)
        d.rectangle((24, 11 - b, 25, 17 - b), fill=CAB)
        for x in (11, 19):
            d.rectangle((x, 15 - b, x + 1, 17 - b), fill=SAP)
            d.line((x - 1, 13 - b, x + 2, 13 - b), fill=CAB)
        d.rectangle((15, 17 - b, 16, 19 - b), fill=PELE_S)
        d.rectangle((11, 20 - b, 20, 21 - b), fill=CAB)
        d.point([(10, 19 - b), (21, 19 - b)], fill=CAB)
    elif lado == "cima":
        d.rounded_rectangle((6, 10 - b, 25, 22 - b), 5, fill=CAB)
        d.line((10, 14 - b, 13, 19 - b), fill="#573a30")
        d.rectangle((12, 23 - b, 19, 24 - b), fill=PELE_S)
    else:
        d.rounded_rectangle((6, 10 - b, 13, 21 - b), 3, fill=CAB)
        d.rectangle((12, 16 - b, 14, 19 - b), fill=PELE_S)
        d.rectangle((20, 15 - b, 21, 17 - b), fill=SAP)
        d.line((19, 13 - b, 22, 13 - b), fill=CAB)
        d.rectangle((25, 17 - b, 27, 19 - b), fill=PELE)
        d.rectangle((19, 20 - b, 25, 21 - b), fill=CAB)
    if not com_chapeu:
        d.rounded_rectangle((6, 5 - b, 25, 13 - b if lado == "cima" else 11 - b), 5, fill=CAB)
        d.line((11, 7 - b, 18, 6 - b), fill="#6e4b3e")
        return
    d.ellipse((5, 2 - b, 15, 11 - b), fill=BRANCO)
    d.ellipse((16, 2 - b, 26, 11 - b), fill=BRANCO_S)
    d.ellipse((9, 1 - b, 22, 10 - b), fill="#f6f3ea")
    d.rectangle((8, 8 - b, 23, 11 - b), fill=BRANCO)
    d.line((8, 11 - b, 23, 11 - b), fill=BRANCO_S)


for roupa, arquivo in (("pizzaria", "jogador"), ("casa", "jogador_casa"), ("bunker", "jogador_bunker")):
    folha_j = Image.new("RGBA", (128, 176), (0, 0, 0, 0))
    for l, lado in enumerate(("baixo", "cima", "esquerda", "direita")):
        for passo in range(4):
            q = boneco(lado if l < 2 else "lado", passo, roupa)
            if lado == "esquerda":
                q = q.transpose(Image.FLIP_LEFT_RIGHT)
            folha_j.paste(q, (passo * 32, l * 44))
    folha_j.save(saida / f"{arquivo}.png")
print(len(quadros), "quadros")
