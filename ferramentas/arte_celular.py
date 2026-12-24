"""Desenhos do celular. Uso: python arte_celular.py <pasta_arte> [copia ampliada]

apps.png: 9 icones de 24x24. contatos.png: 5 fotos de 32x32, na ordem de
Celular.CONTATOS. papel_de_parede.png: dia, tarde e noite, 124x230 cada.
cartao.png: o cartao do banco, 116x62. No jogo tudo aparece no dobro do tamanho,
menos as fotos."""
import random
import sys
from pathlib import Path
from PIL import Image, ImageDraw

pasta = Path(sys.argv[1])


def cor(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def mistura(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(cor(a), cor(b)))


def degrade(w, h, cima, baixo, raio):
    """Fundo que muda de cor em faixas, com os cantos redondos."""
    im = Image.new("RGBA", (w, h))
    d = ImageDraw.Draw(im)
    faixas = 8
    for y in range(h):
        d.line((0, y, w, y), fill=mistura(cima, baixo, (y * faixas // h) / (faixas - 1)))
    recorte = Image.new("L", (w, h), 0)
    ImageDraw.Draw(recorte).rounded_rectangle((0, 0, w - 1, h - 1), raio, fill=255)
    im.putalpha(recorte)
    return im, d


# --- aplicativos ---

def zipzop():
    im, d = degrade(24, 24, "#4fd07a", "#1f8a4a", 6)
    d.ellipse((4, 4, 19, 17), fill="#ffffff")
    d.polygon([(6, 14), (5, 20), (11, 16)], fill="#ffffff")
    d.line((8, 8, 15, 8), fill="#1f8a4a")
    d.line((15, 8, 8, 13), fill="#1f8a4a")
    d.line((8, 13, 15, 13), fill="#1f8a4a")
    return im


def feirao():
    im, d = degrade(24, 24, "#ffb04a", "#d9581f", 6)
    d.rectangle((5, 12, 18, 19), fill="#fff4e0")
    d.rectangle((9, 14, 14, 19), fill="#a8401a")
    for i, x in enumerate(range(4, 20, 4)):
        d.rectangle((x, 6, x + 3, 10), fill="#e23b2e" if i % 2 == 0 else "#ffffff")
        d.ellipse((x, 9, x + 3, 12), fill="#e23b2e" if i % 2 == 0 else "#ffffff")
    d.rectangle((4, 5, 19, 5), fill="#8a2f14")
    return im


def beco():
    im, d = degrade(24, 24, "#8a4fc0", "#2f1748", 6)
    d.ellipse((5, 3, 18, 18), fill="#1b1026")
    d.rectangle((4, 16, 19, 23), fill="#1b1026")
    d.ellipse((8, 7, 15, 16), fill="#3a2550")
    d.rectangle((8, 10, 10, 11), fill="#ffe25a")
    d.rectangle((13, 10, 15, 11), fill="#ffe25a")
    recorte = Image.new("L", (24, 24), 0)
    ImageDraw.Draw(recorte).rounded_rectangle((0, 0, 23, 23), 6, fill=255)
    im.putalpha(recorte)
    return im


def banco():
    im, d = degrade(24, 24, "#5aa2ea", "#1f4f98", 6)
    d.polygon([(4, 9), (12, 4), (19, 9)], fill="#ffffff")
    for x in (5, 9, 13, 17):
        d.rectangle((x, 11, x + 1, 16), fill="#ffffff")
    d.rectangle((4, 18, 19, 19), fill="#ffffff")
    d.point((12, 7), fill="#1f4f98")
    return im


def lanterna():
    im, d = degrade(24, 24, "#5b6577", "#262c39", 6)
    d.polygon([(7, 9), (16, 9), (14, 13), (9, 13)], fill="#c9d2dc")
    d.rectangle((9, 13, 14, 20), fill="#8d99ae")
    d.rectangle((11, 15, 12, 17), fill="#e23b2e")
    d.rectangle((7, 7, 16, 8), fill="#ffe25a")
    for a, b in (((5, 5), (3, 3)), ((11, 5), (11, 2)), ((18, 5), (20, 3))):
        d.line((*a, *b), fill="#ffe25a")
    return im


def ajuda():
    im, d = degrade(24, 24, "#b7c0cc", "#69748a", 6)
    d.rounded_rectangle((4, 7, 19, 17), 2, fill="#ffffff")
    for y in (9, 12):
        for x in range(6, 18, 3):
            d.rectangle((x, y, x + 1, y + 1), fill="#69748a")
    d.rectangle((8, 15, 15, 15), fill="#69748a")
    return im


def metas():
    im, d = degrade(24, 24, "#ffd35a", "#d9861a", 6)
    d.ellipse((4, 4, 19, 19), fill="#ffffff")
    d.ellipse((7, 7, 16, 16), fill="#d0392b")
    d.ellipse((10, 10, 13, 13), fill="#ffffff")
    d.line((12, 11, 20, 3), fill="#5a3a1a", width=2)
    return im


def obras():
    im, d = degrade(24, 24, "#c98a52", "#6e4426", 6)
    d.line((6, 19, 14, 11), fill="#f2d2a0", width=3)
    d.polygon([(10, 7), (14, 4), (20, 10), (17, 14)], fill="#c3ccd4")
    d.line((14, 4, 20, 10), fill="#ffffff")
    return im


def garagem():
    im, d = degrade(24, 24, "#5fc0cc", "#235f6a", 6)
    d.rounded_rectangle((7, 6, 16, 13), 3, fill="#ffffff")
    d.rectangle((9, 8, 14, 11), fill="#235f6a")
    d.rounded_rectangle((4, 11, 19, 17), 2, fill="#ffffff")
    for x in (5, 16):
        d.rectangle((x, 13, x + 2, 14), fill="#ffb04a")
        d.rectangle((x, 18, x + 2, 19), fill="#1b2a30")
    return im


# --- fotos dos contatos ---

def foto(cima, baixo, desenhar):
    im, d = degrade(32, 32, cima, baixo, 15)
    recorte = im.getchannel("A")
    desenhar(d)
    im.putalpha(recorte)
    return im


def rosto(d, pele, sombra, x=10, y=9, w=11, h=13):
    d.rectangle((x + 3, y + h - 2, x + w - 3, y + h + 4), fill=sombra)
    d.rounded_rectangle((x, y, x + w, y + h), 4, fill=pele)
    for olho in (x + 3, x + w - 4):
        d.rectangle((olho, y + 6, olho + 1, y + 7), fill="#2a1c1c")


def mae(d):
    d.ellipse((11, 1, 20, 9), fill="#4a2c1e")
    d.ellipse((7, 5, 24, 24), fill="#4a2c1e")
    rosto(d, "#e0a87c", "#c08a60")
    d.rectangle((10, 9, 21, 11), fill="#4a2c1e")
    d.line((13, 19, 18, 19), fill="#c0392b")
    for x in (9, 22):
        d.rectangle((x, 18, x, 19), fill="#ffd35a")
    d.ellipse((5, 25, 26, 40), fill="#e05a8a")


def ze(d):
    d.ellipse((6, 4, 25, 26), fill="#33204a")
    rosto(d, "#f0c8a4", "#cfa07c")
    d.rectangle((10, 9, 21, 11), fill="#1b1026")
    d.rectangle((11, 14, 14, 16), fill="#14151b")
    d.rectangle((17, 14, 20, 16), fill="#14151b")
    d.line((14, 14, 17, 14), fill="#14151b")
    d.point([(12, 14), (18, 14)], fill="#8fa8c8")
    d.line((14, 20, 18, 19), fill="#a8604a")
    d.ellipse((4, 25, 27, 42), fill="#33204a")
    d.line((13, 25, 13, 29), fill="#d9a6e8")
    d.line((18, 25, 18, 29), fill="#d9a6e8")


def oswaldo(d):
    rosto(d, "#f0c39c", "#d09a70", y=7, h=15)
    d.rectangle((9, 11, 10, 16), fill="#c9ccd0")
    d.rectangle((21, 11, 22, 16), fill="#c9ccd0")
    d.line((13, 8, 16, 8), fill="#ffe6cc")
    for x in (11, 17):
        d.rectangle((x, 12, x + 4, 15), outline="#3a3f4c")
    d.rectangle((12, 18, 19, 19), fill="#dfe2e6")
    d.ellipse((4, 25, 27, 42), fill="#f4f1e6")
    d.polygon([(14, 25), (18, 25), (17, 31), (15, 31)], fill="#b03a2e")


def cida(d):
    for x, y in ((7, 6), (12, 3), (17, 3), (21, 7), (6, 12), (22, 12)):
        d.ellipse((x, y, x + 6, y + 6), fill="#d9d4e6")
        d.rectangle((x + 2, y + 2, x + 4, y + 4), fill="#e87fb0")
    rosto(d, "#c98d62", "#a56d45")
    for x in (11, 17):
        d.rectangle((x, 14, x + 4, 17), outline="#7a2f8a")
    d.line((14, 20, 18, 20), fill="#8a2f2a")
    d.ellipse((5, 25, 26, 42), fill="#3f8fa8")
    for x in (10, 16, 21):
        d.point([(x, 28), (x + 1, 30)], fill="#ffd35a")


def familia(d):
    for x, y, pele, cabelo, roupa in ((3, 9, "#e0a87c", "#4a2c1e", "#e05a8a"), (19, 9, "#a86f48", "#1f1512", "#3f8fc4"), (11, 14, "#f0c39c", "#c98a2c", "#5cba5a")):
        d.ellipse((x - 1, y + 9, x + 10, y + 26), fill=roupa)
        d.ellipse((x, y - 1, x + 9, y + 8), fill=cabelo)
        d.rounded_rectangle((x + 1, y + 2, x + 8, y + 10), 3, fill=pele)
        d.point([(x + 3, y + 6), (x + 6, y + 6)], fill="#2a1c1c")


# --- papel de parede: o morro visto da pizzaria ---

CEUS = [
    (["#4f9fdc", "#8cc8ee", "#d6eef6"], "#5f9a58", "#47803f", 1.0),
    (["#4a3a78", "#d0607a", "#ffb765"], "#5a5a58", "#3f4446", 0.72),
    (["#0d1230", "#1d2752", "#3a4478"], "#1f3340", "#16242e", 0.42),
]
CASAS = ["#d8574a", "#e0a03c", "#4f9ab8", "#7fb060", "#d58ab0", "#c9b89a", "#a8623c"]


def papel(quadro):
    faixas, morro, morro_perto, luz = CEUS[quadro]
    sorte = random.Random(7)
    im = Image.new("RGBA", (124, 230))
    d = ImageDraw.Draw(im)
    px = im.load()
    for y in range(230):
        t = min(y / 165, 0.999) * (len(faixas) - 1)
        i = int(t)
        for x in range(124):
            # Pontilhado entre uma cor e outra, como nos jogos antigos
            passo = t - i + ((x + y) % 2 - 0.5) * 0.08
            px[x, y] = (*mistura(faixas[i], faixas[i + 1], max(0, min(1, round(passo * 9) / 9))), 255)
    if quadro == 2:
        for _ in range(60):
            px[sorte.randrange(124), sorte.randrange(110)] = (225, 230, 255, 255)
        d.ellipse((88, 58, 105, 75), fill="#f4eecb")
        d.ellipse((84, 55, 100, 71), fill=tuple(px[80, 62][:3]))
    else:
        d.ellipse((84, 62, 104, 82) if quadro == 0 else (50, 96, 78, 124), fill="#fff2b8" if quadro == 0 else "#ffe08a")
        nuvem = "#ffffff" if quadro == 0 else "#f0899a"
        for x, y, w in ((8, 66, 30), (58, 88, 36), (96, 48, 24), (24, 104, 24)):
            d.rounded_rectangle((x, y, x + w, y + 5), 2, fill=nuvem)
            d.ellipse((x + w // 4, y - 4, x + w // 4 + 11, y + 5), fill=nuvem)

    def topo(x):
        return int(142 - 26 * max(0, 1 - abs(x - 38) / 60) - 14 * max(0, 1 - abs(x - 104) / 34))

    for x in range(124):
        d.line((x, topo(x), x, 230), fill=morro)
    # Casinhas empilhadas no morro, de tras para a frente
    for y in range(124, 206, 9):
        for x in range(-4 + y % 7, 124, 11):
            if y < topo(max(0, min(123, x + 5))) + 6 or sorte.random() < 0.14:
                continue
            w, h = sorte.randint(9, 12), sorte.randint(9, 13)
            base = tuple(round(c * luz) for c in cor(sorte.choice(CASAS)))
            escura = tuple(round(c * 0.72) for c in base)
            d.rectangle((x, y - h + 9, x + w, y + 9), fill=base)
            d.rectangle((x, y - h + 9, x + w, y - h + 10), fill=escura)
            d.line((x + w, y - h + 9, x + w, y + 9), fill=escura)
            for jx in (x + 2, x + 6):
                acesa = sorte.random() < (0.05, 0.5, 0.7)[quadro]
                d.rectangle((jx, y - h + 13, jx + 1, y - h + 15), fill="#ffe28a" if acesa else escura)
            if sorte.random() < 0.3:  # caixa d'agua
                d.rectangle((x + 3, y - h + 5, x + 7, y - h + 8), fill=tuple(round(c * luz) for c in (70, 130, 200)))
    d.rectangle((0, 206, 124, 230), fill=morro_perto)
    # Poste com os fios
    poste = tuple(round(c * luz * 0.55) for c in (120, 100, 90))
    d.rectangle((110, 92, 112, 230), fill=poste)
    d.rectangle((102, 98, 120, 99), fill=poste)
    for y0 in (99, 105):
        for x in range(104):
            px[x, int(y0 + 10 * (1 - ((x - 52) / 52) ** 2))] = (*poste, 255)
    recorte = Image.new("L", im.size, 0)
    ImageDraw.Draw(recorte).rounded_rectangle((0, 0, 123, 229), 9, fill=255)
    im.putalpha(recorte)
    return im


def cartao():
    im, d = degrade(116, 62, "#3f7fd0", "#16356e", 6)
    recorte = im.getchannel("A")
    for i in range(3):
        d.ellipse((66 + i * 12, -26 + i * 10, 146 + i * 12, 54 + i * 10), outline=mistura("#3f7fd0", "#8ab8f0", 0.5 - i * 0.12))
    d.rounded_rectangle((8, 12, 21, 21), 2, fill="#e2b84a")
    d.line((8, 16, 21, 16), fill="#a37f26")
    d.line((14, 12, 14, 21), fill="#a37f26")
    # Fatia de pizza no lugar da bandeira
    d.polygon([(94, 44), (108, 44), (101, 57)], fill="#f2c04a")
    d.rectangle((93, 42, 109, 44), fill="#c07a34")
    for x, y in ((98, 47), (103, 47), (100, 51)):
        d.rectangle((x, y, x + 1, y + 1), fill="#d0392b")
    im.putalpha(recorte)
    return im


def fileira(quadros):
    w, h = quadros[0].size
    im = Image.new("RGBA", (w * len(quadros), h))
    for n, q in enumerate(quadros):
        im.paste(q, (n * w, 0))
    return im


tudo = {
    "apps": fileira([zipzop(), feirao(), beco(), banco(), lanterna(), ajuda(), metas(), obras(), garagem()]),
    "contatos": fileira([foto("#ffd0a8", "#e88a6a", mae), foto("#8a5ab8", "#4a2a70", ze), foto("#a8c8d8", "#5a8298", oswaldo),
                         foto("#f0d890", "#c89a4a", cida), foto("#b8e0a0", "#6aa860", familia)]),
    "papel_de_parede": fileira([papel(i) for i in range(3)]),
    "cartao": cartao(),
}
for nome, im in tudo.items():
    im.save(pasta / f"{nome}.png")
print(len(tudo), "desenhos do celular")

if len(sys.argv) > 2:
    ver = Image.new("RGB", (450, 310), "#6a6070")
    x = 2
    for nome in ("apps", "contatos"):
        ver.paste(tudo[nome], (x, 4), tudo[nome])
        x += tudo[nome].width + 6
    ver.paste(tudo["cartao"], (2, 244), tudo["cartao"])
    ver.paste(tudo["papel_de_parede"], (2, 42 - 32 + 30), tudo["papel_de_parede"])
    ver.resize((ver.width * 3, ver.height * 3), Image.NEAREST).save(sys.argv[2])
