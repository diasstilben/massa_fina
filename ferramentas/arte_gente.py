"""As pessoas do bairro (arte/gente.png) e as pizzas prontas (arte/pizzas.png).
Uso: python arte_gente.py <pasta_arte> [copia ampliada para conferir]

gente.png: cada pessoa ocupa 4 colunas (os passos) e as linhas sao os lados, na
mesma ordem do jogador: baixo, cima, esquerda, direita. Depois dos nove do bairro
vem dois policiais, o sujeito de capuz, o Paulinho, de rubro-negro, o assaltante, a
Dona Cida, o Marreco, a Madrinha, a equipe (cozinheiro, garconete e jardineiro) e
os quatro vizinhos novos, a delegada, cinco compradores de fora do bairro e tres moradores de rua."""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

pasta = Path(sys.argv[1])
E = (36, 26, 28, 255)
SAPATO = "#2b2224"
P1, P2, P3, P4 = ("#f0bd95", "#cf9670"), ("#d99a70", "#b87750"), ("#a86b45", "#85502f"), ("#6f4530", "#52301f")

# pele, cabelo, camisa, sombra da camisa, calca, sombra da calca, estilo
PESSOAS = [
    (P3, "#241a18", "#3f8fc4", "#2c6a96", "#46506a", "#333b50", "curto"),
    (P1, "#a3562a", "#e6a13a", "#b87a22", "#7a4a68", "#5a344d", "longo"),
    (P4, "#1d1614", "#f0e9d8", "#c4bba4", "#3b5b48", "#2a4234", "curto"),
    (P2, "#4a2f22", "#d8574a", "#a43c32", "#59616e", "#434a55", "bone"),
    (P1, "#cfcac0", "#7f9f6a", "#5f7c4d", "#6b5a48", "#4f4234", "careca"),
    (P3, "#2a1d1a", "#c65a9a", "#963f73", "#3f6f7a", "#2f5660", "longo"),
    (P2, "#d9b356", "#5b4a8a", "#433567", "#2f3440", "#21252e", "coque"),
    (P4, "#1d1614", "#f2cf3c", "#c4a322", "#3a5a9a", "#2a4376", "bone"),
    (P1, "#3a2620", "#5fb0a0", "#438579", "#8a6a48", "#6b5035", "curto"),
    (P2, "#2a1d1a", "#5a7394", "#435873", "#2c3950", "#1f293b", "quepe"),
    (P4, "#1d1614", "#5a7394", "#435873", "#2c3950", "#1f293b", "quepe"),
    (P1, "#3a2620", "#565b68", "#3e424d", "#2f3440", "#21252e", "capuz"),
    (P3, "#1d1614", "#d3202c", "#a11620", "#22242e", "#16171e", "paulinho"),
    (P1, "#2a2326", "#2f6b4f", "#1f4a37", "#3a3f52", "#2a2e3d", "touca"),
    (("#c98d62", "#a56d45"), "#d9d4e6", "#3f8fa8", "#2c6a80", "#8a5a94", "#68406f", "bobes"),
    (P2, "#1d1614", "#e8772e", "#b3551a", "#2f3440", "#21252e", "corrente"),
    (P3, "#2a1420", "#b3203a", "#7e1428", "#4a1524", "#34101a", "madame"),
    (P2, "#6a625c", "#f4f1e6", "#cfc8b8", "#3a3f52", "#2a2e3d", "chef"),
    (("#8a5a3a", "#6a4329"), "#1d1210", "#c9372c", "#962820", "#22242e", "#16171e", "avental"),
    (("#c98d62", "#a56d45"), "#3a2418", "#7a9a4a", "#5a7634", "#5a4632", "#413223", "palha"),
    (P1, "#e87fb0", "#22242e", "#16171e", "#8fd0d8", "#5fa0aa", "longo"),
    (P4, "#1d1614", "#e8e4da", "#bdb7a8", "#22242e", "#16171e", "gravata"),
    (P3, "#241a18", "#8fd0c8", "#5fa098", "#f0f4f4", "#c4cfd0", "coque"),
    (("#f7cdb4", "#dba68c"), "#d9803a", "#4fae5a", "#37803f", "#d8c49a", "#b39e74", "gringo"),
    (P3, "#3a2016", "#2c3950", "#1f293b", "#22242e", "#16171e", "delegada"),
    # Gente de fora do bairro, que vem pelo que sai do bunker
    (P2, "#e8c860", "#35b0a8", "#23827c", "#e0b25a", "#b3893c", "surfista"),
    (P1, "#3a2a22", "#3b4458", "#2a3142", "#2f3747", "#212734", "terno"),
    (P1, "#1a1418", "#1d1b20", "#121014", "#2b3a5c", "#1e2942", "metaleiro"),
    (P3, "#241a18", "#f0569a", "#b83a72", "#2a2730", "#1b1920", "academia"),
    (P4, "#1d1614", "#f0a030", "#bd7a1e", "#4a5a86", "#354264", "mochileiro"),
    # Moradores de rua, que pedem uma pizza
    (P2, "#b9b2a6", "#6b5a44", "#4e412f", "#4a4a44", "#34342f", "barbudo"),
    (P3, "#a8a29a", "#7a4a4a", "#5a3434", "#5a5248", "#403a32", "manta"),
    (P4, "#1d1614", "#8a8a7a", "#66665a", "#54483a", "#3b3228", "remendo"),
]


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


def capuz(d, lado, b, cam, cam_s, pele):
    """Capuz fechado e oculos escuros."""
    d.rounded_rectangle((4, 5 - b, 27, 26 - b), 8, fill=cam)
    d.line((10, 6 - b, 19, 6 - b), fill="#747a89")
    if lado == "cima":
        d.line((15, 8 - b, 15, 22 - b), fill=cam_s)
        d.rectangle((9, 25 - b, 22, 26 - b), fill=cam_s)
    elif lado == "baixo":
        d.rounded_rectangle((8, 10 - b, 23, 24 - b), 4, fill=cam_s)
        d.rounded_rectangle((9, 12 - b, 22, 23 - b), 4, fill=pele)
        d.rectangle((9, 14 - b, 22, 15 - b), fill="#15151a")
        d.rectangle((10, 15 - b, 14, 17 - b), fill="#15151a")
        d.rectangle((17, 15 - b, 21, 17 - b), fill="#15151a")
        d.point([(11, 15 - b), (18, 15 - b)], fill="#8fa0b8")
        d.line((14, 21 - b, 18, 20 - b), fill="#8a5a44")
        d.line((13, 26 - b, 12, 31 - b), fill="#d5d9e0")
        d.line((18, 26 - b, 19, 31 - b), fill="#d5d9e0")
    else:
        d.rounded_rectangle((16, 10 - b, 26, 24 - b), 3, fill=cam_s)
        d.rounded_rectangle((18, 12 - b, 26, 23 - b), 2, fill=pele)
        d.rectangle((18, 14 - b, 26, 17 - b), fill="#15151a")
        d.point((22, 15 - b), fill="#8fa0b8")
        d.line((22, 21 - b, 25, 21 - b), fill="#8a5a44")


def touca(d, lado, b):
    """Gorro enterrado e lenco vermelho no rosto."""
    d.rounded_rectangle((5, 5 - b, 26, 13 - b), 5, fill="#2b2f3a")
    d.rectangle((5, 11 - b, 26, 13 - b), fill="#454b5a")
    if lado == "cima":
        d.rectangle((6, 19 - b, 25, 21 - b), fill="#8f2a24")
        return
    x = 7 if lado == "baixo" else 14
    d.rounded_rectangle((x, 18 - b, 25, 25 - b), 2, fill="#c23b31")
    d.line((x, 19 - b, 25, 19 - b), fill="#e06a5c")
    for i in range(x + 2, 24, 4):
        d.point((i, 22 - b), fill="#f4d9d2")


def listrar(im, b, cam, cam_s):
    """Camisa rubro-negra: faixas deitadas, com a sombra do lado."""
    px = im.load()
    claro, escuro = (tuple(int(c[i:i + 2], 16) for i in (1, 3, 5)) for c in (cam, cam_s))
    for y in range(23 - b, 37):
        if (y + b - 23) // 2 % 2 == 0:
            continue
        for x in range(32):
            if px[x, y][:3] == claro and px[x, y][3]:
                px[x, y] = (30, 26, 30, 255)
            elif px[x, y][:3] == escuro and px[x, y][3]:
                px[x, y] = (16, 14, 18, 255)


def paulinho(d, lado, b, pele):
    """Careca, de barba, oculos escuros e a corrente grossa de ouro."""
    ouro, brilho = "#ffc933", "#fff0a8"
    d.rounded_rectangle((6, 7 - b, 25, 14 - b), 5, fill=pele)
    if lado != "cima":
        x = 10 if lado == "baixo" else 14
        d.line((x, 8 - b, x + 4, 8 - b), fill="#d09a72")
    if lado == "baixo":
        d.rectangle((11, 20 - b, 20, 25 - b), fill="#1d1614")
        d.rectangle((13, 22 - b, 18, 22 - b), fill="#c98a70")
    elif lado == "lado":
        d.rectangle((17, 20 - b, 25, 25 - b), fill="#1d1614")
        d.rectangle((22, 22 - b, 25, 22 - b), fill="#c98a70")
    if lado == "cima":
        d.line((11, 26 - b, 20, 26 - b), fill=ouro)
        return
    if lado == "baixo":
        d.rectangle((9, 14 - b, 22, 15 - b), fill="#15151a")
        d.rectangle((9, 15 - b, 14, 17 - b), fill="#15151a")
        d.rectangle((17, 15 - b, 22, 17 - b), fill="#15151a")
        d.point([(10, 15 - b), (18, 15 - b)], fill="#9fb4cc")
        for x, y in ((10, 26), (11, 27), (12, 28), (13, 29), (18, 29), (19, 28), (20, 27), (21, 26)):
            d.rectangle((x, y - b, x, y + 1 - b), fill=ouro)
        d.rectangle((14, 30 - b, 17, 32 - b), fill=ouro)
        d.point([(14, 30 - b), (11, 27 - b), (20, 27 - b)], fill=brilho)
    else:
        d.rectangle((17, 14 - b, 25, 17 - b), fill="#15151a")
        d.line((11, 15 - b, 17, 15 - b), fill="#15151a")
        d.point((22, 15 - b), fill="#9fb4cc")
        for x, y in ((14, 26), (16, 27), (18, 28), (19, 29)):
            d.rectangle((x, y - b, x + 1, y + 1 - b), fill=ouro)
        d.rectangle((19, 30 - b, 21, 32 - b), fill=ouro)
        d.point((20, 30 - b), fill=brilho)


def pessoa(cores, lado, passo):
    (pele, pele_s), cab, cam, cam_s, cal, cal_s, estilo = cores
    im = Image.new("RGBA", (32, 44), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    b = 1 if passo in (1, 3) else 0
    e, r = (2 if passo == 1 else 0), (2 if passo == 3 else 0)
    policia = estilo == "quepe"
    if lado == "lado":
        a = 3 if b else 0
        d.rectangle((12 - a, 33, 16 - a, 38), fill=cal_s)
        d.rectangle((11 - a, 38, 17 - a, 40), fill=SAPATO)
        d.rectangle((15 + a, 33, 19 + a, 38), fill=cal)
        d.rectangle((15 + a, 38, 21 + a, 40), fill=SAPATO)
        d.rounded_rectangle((10, 23 - b, 22, 35 - b), 3, fill=cam)
        d.rectangle((10, 26 - b, 12, 34 - b), fill=cam_s)
        bx = (0, 2, 0, -2)[passo]
        d.rounded_rectangle((13 + bx, 25 - b, 17 + bx, 32 - b), 2, fill=cam, outline=cam_s)
        d.rectangle((14 + bx, 32 - b, 17 + bx, 34 - b), fill=pele)
        if policia:
            d.rectangle((10, 33 - b, 22, 34 - b), fill=SAPATO)
    else:
        d.rectangle((10, 33, 14, 38 - e), fill=cal)
        d.rectangle((17, 33, 21, 38 - r), fill=cal_s)
        d.rectangle((9, 38 - e, 14, 40 - e), fill=SAPATO)
        d.rectangle((17, 38 - r, 22, 40 - r), fill=SAPATO)
        d.rounded_rectangle((8, 23 - b, 23, 35 - b), 3, fill=cam)
        d.rectangle((21, 26 - b, 23, 34 - b), fill=cam_s)
        for x, s in ((5, r), (23, e)):
            d.rounded_rectangle((x, 25 - b, x + 3, 32 - b - s // 2), 1, fill=cam if x == 5 else cam_s)
            d.rectangle((x, 32 - b - s // 2, x + 3, 34 - b - s // 2), fill=pele)
        if policia:
            d.rectangle((8, 33 - b, 23, 34 - b), fill=SAPATO)
            if lado == "baixo":
                d.rectangle((15, 33 - b, 16, 34 - b), fill="#e2c04a")
                d.rectangle((18, 27 - b, 20, 29 - b), fill="#e2c04a")
    if estilo == "paulinho":
        listrar(im, b, cam, cam_s)
    # cabelo comprido fica atras da cabeca
    if estilo == "longo" and lado != "cima":
        d.rounded_rectangle((4, 9 - b, 27 if lado == "baixo" else 17, 28 - b), 5, fill=cab)
    d.rounded_rectangle((6, 9 - b, 25, 25 - b), 6, fill=pele)
    if lado == "baixo":
        d.rectangle((22, 13 - b, 24, 22 - b), fill=pele_s)
        for x in (11, 19):
            d.rectangle((x, 15 - b, x + 1, 17 - b), fill=SAPATO)
        d.rectangle((15, 18 - b, 16, 19 - b), fill=pele_s)
        d.line((13, 22 - b, 18, 22 - b), fill=pele_s)
    elif lado == "lado":
        d.rectangle((12, 16 - b, 14, 19 - b), fill=pele_s)
        d.rectangle((20, 15 - b, 21, 17 - b), fill=SAPATO)
        d.rectangle((25, 17 - b, 26, 19 - b), fill=pele)
        d.line((21, 22 - b, 24, 22 - b), fill=pele_s)
    # cabelo por cima
    if estilo == "capuz":
        capuz(d, lado, b, cam, cam_s, pele)
    elif estilo == "touca":
        touca(d, lado, b)
    elif estilo == "paulinho":
        paulinho(d, lado, b, pele)
    elif estilo == "careca":
        if lado == "cima":
            d.rectangle((6, 17 - b, 25, 21 - b), fill=cab)
        elif lado == "lado":
            d.rectangle((6, 15 - b, 11, 20 - b), fill=cab)
        else:
            d.rectangle((6, 14 - b, 7, 19 - b), fill=cab)
            d.rectangle((24, 14 - b, 25, 19 - b), fill=cab)
    else:
        if lado == "cima":
            d.rounded_rectangle((5, 6 - b, 26, (27 if estilo == "longo" else 22) - b), 6, fill=cab)
        elif lado == "lado":
            d.rounded_rectangle((5, 6 - b, 24, 13 - b), 5, fill=cab)
            d.rounded_rectangle((5, 8 - b, 12, 20 - b), 3, fill=cab)
        else:
            d.rounded_rectangle((5, 6 - b, 26, 13 - b), 5, fill=cab)
            d.rectangle((5, 11 - b, 7, 17 - b), fill=cab)
            d.rectangle((24, 11 - b, 26, 17 - b), fill=cab)
        d.line((10, 8 - b, 16, 8 - b), fill=tuple(min(255, int(cab[i:i + 2], 16) + 40) for i in (1, 3, 5)))
    if estilo == "coque":
        d.ellipse((11, 1 - b, 20, 9 - b) if lado != "lado" else (4, 2 - b, 13, 10 - b), fill=cab)
    if estilo == "bobes":
        for i, x in enumerate((5, 11, 17, 22)):
            d.ellipse((x, 5 - b + (i in (0, 3)) * 3, x + 6, 11 - b + (i in (0, 3)) * 3), fill="#d9d4e6")
            d.rectangle((x + 2, 7 - b + (i in (0, 3)) * 3, x + 4, 9 - b + (i in (0, 3)) * 3), fill="#e87fb0")
        if lado == "baixo":
            for x in (9, 17):
                d.rectangle((x, 14 - b, x + 5, 18 - b), outline="#7a2f8a")
        elif lado == "lado":
            d.rectangle((19, 14 - b, 23, 18 - b), outline="#7a2f8a")
    if estilo == "corrente":
        d.rounded_rectangle((5, 4 - b, 26, 12 - b), 4, fill="#f4f1e6")
        d.line((9, 5 - b, 20, 5 - b), fill="#ffffff")
        # Bone virado para tras
        if lado == "cima":
            d.rectangle((8, 12 - b, 23, 14 - b), fill="#c4bba4")
        elif lado == "lado":
            d.rectangle((2, 10 - b, 8, 12 - b), fill="#c4bba4")
        if lado != "cima":
            d.line((11, 26 - b, 15, 29 - b), fill="#ffd35a")
            d.line((20, 26 - b, 16, 29 - b), fill="#ffd35a")
            d.rectangle((14, 29 - b, 17, 31 - b), fill="#ffd35a")
    if estilo == "chef":
        d.rectangle((7, 6 - b, 24, 11 - b), fill="#f4f1e6")
        for x in (5, 11, 17):
            d.ellipse((x, 0, x + 9, 8 - b), fill="#ffffff")
        d.line((7, 11 - b, 24, 11 - b), fill="#cfc8b8")
        if lado != "cima":
            x = 12 if lado == "baixo" else 19
            d.rectangle((x, 20 - b, x + 7 if lado == "baixo" else x + 5, 21 - b), fill="#6a625c")
    if estilo == "avental":
        d.ellipse((11, 0, 20, 8 - b) if lado != "lado" else (3, 2 - b, 12, 10 - b), fill=cab)
        d.line((7, 9 - b, 24, 9 - b), fill="#ffd35a")
        if lado == "baixo":
            d.rectangle((11, 28 - b, 20, 36 - b), fill="#f4f1e6")
            d.line((11, 32 - b, 20, 32 - b), fill="#cfc8b8")
        elif lado == "lado":
            d.rectangle((19, 28 - b, 22, 36 - b), fill="#f4f1e6")
    if estilo == "palha":
        d.rounded_rectangle((8, 3 - b, 23, 10 - b), 3, fill="#e2bd74")
        d.rectangle((3, 10 - b, 28, 12 - b), fill="#c99a4a")
        d.line((8, 9 - b, 23, 9 - b), fill="#8a3a2a")
        if lado == "baixo":
            d.rectangle((11, 27 - b, 12, 35 - b), fill="#3a5a8a")
            d.rectangle((19, 27 - b, 20, 35 - b), fill="#3a5a8a")
    if estilo == "surfista":
        # Cabelo queimado de sol, colar de conchas e a camisa florida
        if lado == "baixo":
            for x in (4, 25):
                d.rectangle((x, 10 - b, x + 2, 23 - b), fill=cab)
            for x in range(11, 21, 2):
                d.point((x, 26 - b), fill="#fff6e0")
        elif lado == "lado":
            d.rectangle((5, 10 - b, 10, 24 - b), fill=cab)
        else:
            d.rectangle((6, 18 - b, 25, 25 - b), fill=cab)
        if lado != "cima":
            for x, y in ((11, 29), (18, 31), (14, 33), (20, 28)):
                d.point((x, y - b), fill="#fbe38c")
                d.point((x + 1, y - b), fill="#e8553c")
    if estilo == "terno" and lado != "cima":
        x = 13 if lado == "baixo" else 18
        d.polygon([(x, 25 - b), (x + 5, 25 - b), (x + 3, 31 - b), (x + 2, 31 - b)], fill="#f4f1e6")
        d.line((x + 2, 26 - b, x + 2, 31 - b), fill="#2f6fb0")
        d.line((x + 3, 26 - b, x + 3, 31 - b), fill="#2f6fb0")
        for ox in ((9, 17) if lado == "baixo" else (19,)):
            d.rectangle((ox, 14 - b, ox + 5, 18 - b), outline="#5a3a22")
    if estilo == "metaleiro":
        if lado == "baixo":
            for x in (4, 24):
                d.rectangle((x, 10 - b, x + 3, 29 - b), fill=cab)
            d.rectangle((12, 20 - b, 19, 24 - b), fill="#2a1f22")
            d.rectangle((14, 22 - b, 17, 22 - b), fill="#b97a68")
            d.polygon([(14, 27 - b), (17, 27 - b), (17, 30 - b), (14, 30 - b)], fill="#e8e4da")
            d.point([(15, 28 - b), (17, 28 - b)], fill="#1d1b20")
        elif lado == "lado":
            d.rectangle((5, 10 - b, 12, 30 - b), fill=cab)
            d.rectangle((19, 20 - b, 25, 24 - b), fill="#2a1f22")
        else:
            d.rounded_rectangle((5, 10 - b, 26, 31 - b), 4, fill=cab)
            d.line((12, 12 - b, 12, 28 - b), fill="#3a3036")
    if estilo == "academia":
        # Faixa na testa, rabo de cavalo e a garrafinha
        if lado == "cima":
            d.rounded_rectangle((13, 12 - b, 18, 29 - b), 2, fill=cab)
            d.rectangle((13, 12 - b, 18, 13 - b), fill="#7ce0d0")
        elif lado == "lado":
            d.rounded_rectangle((2, 10 - b, 7, 25 - b), 2, fill=cab)
            d.rectangle((10, 11 - b, 24, 12 - b), fill="#7ce0d0")
        else:
            d.rectangle((6, 11 - b, 25, 12 - b), fill="#7ce0d0")
            d.line((13, 22 - b, 18, 22 - b), fill="#c0405a")
        d.rectangle((25, 30 - b, 28, 35 - b), fill="#7ce0d0")
        d.rectangle((26, 29 - b, 27, 29 - b), fill="#f4f1e6")
    if estilo == "mochileiro":
        # Fone no pescoco e a mochila nas costas
        d.rounded_rectangle((5, 3 - b, 26, 12 - b), 5, fill=cab)
        for x in range(6, 26, 4):
            d.point((x, 4 - b), fill="#4a3a34")
        if lado == "cima":
            d.rounded_rectangle((10, 24 - b, 21, 35 - b), 2, fill="#3f8f5a")
            d.rectangle((12, 29 - b, 19, 33 - b), fill="#2c6b42")
        elif lado == "lado":
            d.rounded_rectangle((6, 24 - b, 11, 34 - b), 2, fill="#3f8f5a")
            d.rectangle((19, 24 - b, 22, 26 - b), fill="#e8e4da")
        else:
            for x in (10, 20):
                d.rectangle((x, 25 - b, x + 1, 33 - b), fill="#3f8f5a")
            d.rectangle((9, 23 - b, 11, 26 - b), fill="#e8e4da")
            d.rectangle((20, 23 - b, 22, 26 - b), fill="#e8e4da")
    if estilo == "barbudo":
        # Gorro de la, barba comprida e o casaco remendado
        d.rounded_rectangle((5, 3 - b, 26, 12 - b), 5, fill="#3f5f6a")
        d.rectangle((5, 10 - b, 26, 12 - b), fill="#5a8290")
        if lado == "baixo":
            d.rounded_rectangle((8, 19 - b, 23, 29 - b), 3, fill=cab)
            d.rectangle((13, 22 - b, 18, 22 - b), fill="#8a5a48")
            d.line((12, 25 - b, 12, 28 - b), fill="#948d82")
            d.line((18, 25 - b, 18, 28 - b), fill="#948d82")
        elif lado == "lado":
            d.rounded_rectangle((16, 19 - b, 26, 29 - b), 3, fill=cab)
            d.rectangle((22, 22 - b, 25, 22 - b), fill="#8a5a48")
        d.rectangle((9, 31 - b, 12, 34 - b) if lado != "cima" else (17, 28 - b, 20, 31 - b), fill="#8f7a4a")
    if estilo == "manta":
        # Lenco no cabelo grisalho e a manta xadrez nos ombros
        d.rounded_rectangle((5, 5 - b, 26, 12 - b), 5, fill="#8a7a4a")
        d.line((7, 11 - b, 24, 11 - b), fill="#b3a066")
        lados = {"baixo": ((4, 24 - b, 11, 36 - b), (20, 24 - b, 27, 36 - b)), "cima": ((5, 24 - b, 26, 37 - b),), "lado": ((8, 24 - b, 18, 37 - b),)}[lado]
        for x0, y0, x1, y1 in lados:
            d.rounded_rectangle((x0, y0, x1, y1), 2, fill="#5f6f8a")
            for x in range(x0 + 2, x1, 4):
                d.line((x, y0 + 1, x, y1 - 1), fill="#8a9ab4")
            for y in range(y0 + 3, y1, 4):
                d.line((x0 + 1, y, x1 - 1, y), fill="#47556e")
    if estilo == "remendo":
        # Camiseta furada, barba por fazer e o saco das latinhas
        d.rectangle((10, 32 - b, 12, 34 - b), fill="#b3703a")
        if lado == "baixo":
            d.rectangle((11, 21 - b, 20, 24 - b), fill="#3a2620")
            d.rectangle((14, 22 - b, 17, 22 - b), fill="#8a5a48")
            d.line((16, 28 - b, 18, 28 - b), fill=pele)
        elif lado == "lado":
            d.rectangle((19, 21 - b, 25, 24 - b), fill="#3a2620")
        x = 23 if lado == "baixo" else 2 if lado == "cima" else 4
        d.rounded_rectangle((x, 28 - b, x + 7, 38 - b), 3, fill="#d8d4c4")
        d.point([(x + 2, 32 - b), (x + 5, 35 - b)], fill="#c9372c")
        d.point([(x + 4, 31 - b), (x + 2, 36 - b)], fill="#3f8fc4")
    if estilo == "gravata" and lado == "baixo":
        d.rectangle((14, 24 - b, 17, 26 - b), fill="#b8302a")
        d.polygon([(15, 26 - b), (16, 26 - b), (18, 32 - b), (15, 34 - b), (13, 32 - b)], fill="#b8302a")
    if estilo == "gringo":
        d.rounded_rectangle((8, 3 - b, 23, 10 - b), 3, fill="#f4f1e6")
        d.rectangle((4, 10 - b, 27, 11 - b), fill="#cfc8b8")
        if lado == "baixo":
            d.rectangle((13, 27 - b, 18, 31 - b), fill="#22242e")
            d.rectangle((15, 28 - b, 16, 29 - b), fill="#8fb8d8")
            d.line((9, 24 - b, 13, 27 - b), fill="#22242e")
            d.line((22, 24 - b, 18, 27 - b), fill="#22242e")
    if estilo == "delegada":
        # Rabo de cavalo, oculos e o distintivo no paleto
        if lado == "cima":
            d.rounded_rectangle((12, 14 - b, 19, 30 - b), 3, fill=cab)
            d.rectangle((13, 15 - b, 18, 16 - b), fill="#c9372c")
        elif lado == "lado":
            d.rounded_rectangle((2, 12 - b, 8, 27 - b), 3, fill=cab)
            d.rectangle((5, 12 - b, 7, 14 - b), fill="#c9372c")
            d.rectangle((19, 14 - b, 23, 18 - b), outline="#15151a")
            d.rectangle((18, 27 - b, 20, 30 - b), fill="#e2c04a")
        else:
            for x in (9, 17):
                d.rectangle((x, 14 - b, x + 5, 18 - b), outline="#15151a")
            d.line((13, 22 - b, 18, 22 - b), fill="#a83a3a")
            d.polygon([(13, 24 - b), (18, 24 - b), (15, 29 - b)], fill="#f4f1e6")
            d.rectangle((19, 27 - b, 21, 30 - b), fill="#e2c04a")
    if estilo == "madame":
        d.ellipse((8, 0, 23, 10 - b), fill=cab)
        d.line((12, 2, 18, 2), fill="#6a3a50")
        if lado != "cima":
            x = 9 if lado == "baixo" else 17
            d.rectangle((x, 14 - b, 23 if lado == "baixo" else 25, 17 - b), fill="#15151a")
            d.point((x + 2, 15 - b), fill="#8fa0b8")
            d.line((13 if lado == "baixo" else 21, 22 - b, 18 if lado == "baixo" else 24, 22 - b), fill="#d8283f")
            for px in (10, 13, 16, 19, 22):
                d.point((px, 26 - b), fill="#f4f1e6")
    if estilo in ("bone", "quepe"):
        base, luz = ("#2c3950", "#4a5f82") if policia else (cam_s, cam)
        d.rounded_rectangle((5, 4 - b, 26, 12 - b), 4, fill=base)
        d.line((9, 5 - b, 20, 5 - b), fill=luz)
        if lado == "baixo":
            d.rectangle((7, 11 - b, 24, 13 - b), fill=SAPATO if policia else luz)
        elif lado == "lado":
            d.rectangle((18, 11 - b, 29, 13 - b), fill=SAPATO if policia else luz)
        if policia and lado != "cima":
            x = 15 if lado == "baixo" else 21
            d.rectangle((x - 1, 6 - b, x + 2, 9 - b), fill="#e2c04a")
    im = contornar(im)
    fim = Image.new("RGBA", (32, 44), (0, 0, 0, 0))
    ImageDraw.Draw(fim).ellipse((5, 36, 27, 43), fill=(12, 8, 10, 95))
    fim.alpha_composite(im)
    return fim


folha = Image.new("RGBA", (len(PESSOAS) * 128, 176), (0, 0, 0, 0))
for n, cores in enumerate(PESSOAS):
    for l, lado in enumerate(("baixo", "cima", "esquerda", "direita")):
        for passo in range(4):
            q = pessoa(cores, lado if l < 2 else "lado", passo)
            if lado == "esquerda":
                q = q.transpose(Image.FLIP_LEFT_RIGHT)
            folha.paste(q, (n * 128 + passo * 32, l * 44))
folha.save(pasta / "gente.png")


def pizza(massa, queijo, recheio):
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((2, 6, 29, 28), fill="#d5d0c2")
    d.ellipse((4, 6, 27, 25), fill=massa)
    d.ellipse((6, 8, 25, 23), fill=queijo)
    recheio(d)
    return contornar(im)


def pontos(cor, luz, lista, r=3):
    def f(d):
        for x, y in lista:
            d.ellipse((x, y, x + r, y + r), fill=cor)
            d.point((x + 1, y + 1), fill=luz)
    return f


def portuguesa(d):
    pontos("#f4f1e6", "#f2b93c", ((9, 11), (18, 10), (14, 17)))(d)
    pontos("#4b8a3a", "#7cc46a", ((14, 11), (20, 16), (10, 17)), 2)(d)
    pontos("#d98a8a", "#f0b8b8", ((17, 14), (12, 14)), 2)(d)


def queimada(d):
    pontos("#0f0b0b", "#4a4040", ((9, 12), (17, 11), (13, 17), (20, 16)))(d)


def quatro_queijos(d):
    pontos("#fffaf0", "#ffffff", ((9, 11), (19, 15)))(d)
    pontos("#e0922e", "#f7c26a", ((17, 9), (11, 17)))(d)
    pontos("#fbe38c", "#ffffff", ((13, 13), (21, 11)), 2)(d)


def romeu(d):
    for x, y in ((9, 11), (15, 9), (20, 13), (12, 16), (17, 18)):
        d.rectangle((x, y, x + 3, y + 3), fill="#a8242c")
        d.line((x, y, x + 2, y), fill="#e0606a")


def verde(d):
    for x, y in ((8, 11), (14, 9), (19, 11), (10, 16), (16, 15), (20, 17)):
        d.ellipse((x, y, x + 5, y + 3), fill="#2f7a35")
        d.line((x + 1, y + 1, x + 4, y + 2), fill="#7cc46a")
    pontos("#c9372c", "#f08a7a", ((13, 13), (18, 14)), 2)(d)


pizzas = [
    pizza("#c98a3f", "#f2cf5a", pontos("#fbe9a8", "#ffffff", ((9, 11), (17, 10), (13, 16), (20, 15)))),
    pizza("#c98a3f", "#efbe4e", pontos("#b8382c", "#e58070", ((9, 11), (17, 10), (13, 16), (20, 15), (13, 12)))),
    pizza("#c98a3f", "#efbe4e", portuguesa),
    pizza("#c98a3f", "#f0d48a", pontos("#fffaf0", "#e8c890", ((8, 12), (13, 10), (19, 12), (11, 17), (17, 17)), 4)),
    pizza("#2a1d1a", "#3a2a24", queimada),
    pizza("#f3e2bd", "#c9402f", pontos("#f7efd8", "#ffffff", ((9, 11), (17, 10), (13, 16), (20, 15), (13, 11)))),  # crua
    pizza("#c98a3f", "#f0c850", quatro_queijos),
    pizza("#d8a058", "#fbeecb", romeu),
    pizza("#c98a3f", "#efbe4e", verde),
]
folha_p = Image.new("RGBA", (32 * len(pizzas), 32), (0, 0, 0, 0))
for n, q in enumerate(pizzas):
    folha_p.paste(q, (n * 32, 0))
folha_p.save(pasta / "pizzas.png")
print(len(PESSOAS), "pessoas e", len(pizzas), "pizzas")

if len(sys.argv) > 2:
    ver = Image.new("RGB", (len(PESSOAS) * 34, 44 * 3 + 34), "#807c74")
    for n in range(len(PESSOAS)):
        for k, l in enumerate((0, 1, 3)):
            q = folha.crop((n * 128 + 32 * k, l * 44, n * 128 + 32 * k + 32, l * 44 + 44))
            ver.paste(q, (n * 34 + 1, k * 44), q)
    ver.paste(folha_p, (0, 133), folha_p)
    ver.resize((ver.width * 3, ver.height * 3), Image.NEAREST).save(sys.argv[2])
