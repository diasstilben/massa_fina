"""Desenhos do celular. Uso: python arte_celular.py <pasta_arte> [copia ampliada]

apps.png: 9 icones de 24x24. contatos.png: 5 fotos de 32x32, na ordem de
Celular.CONTATOS. papel_de_parede.png: dia, tarde e noite, 124x230 cada.
cartao.png: o cartao do banco, 116x62. No jogo tudo aparece no dobro do tamanho,
menos as fotos."""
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
    """Rubro-negro, com o 24 em ouro."""
    im, d = degrade(24, 24, "#d8283a", "#a8141f", 6)
    recorte = im.getchannel("A")
    for y in (4, 12, 20):
        d.rectangle((0, y, 23, y + 3), fill="#1b161a")
    for n, x0 in ((("###", "..#", "###", "#..", "###"), 3), (("#.#", "#.#", "###", "..#", "..#"), 13)):
        for sombra in (1, 0):
            for j, l in enumerate(n):
                for i, c in enumerate(l):
                    if c == "#":
                        x, y = x0 + i * 3, 4 + j * 3
                        d.rectangle((x + sombra, y + sombra, x + 2 + sombra, y + 2 + sombra), fill="#3a0c10" if sombra else "#ffc933" if j else "#ffe58a")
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
    """O Paulinho: careca, de barba, oculos, rubro-negro e a corrente de ouro."""
    d.ellipse((4, 24, 27, 42), fill="#d3202c")
    for y in (26, 30):
        d.rectangle((3, y, 28, y + 1), fill="#1b161a")
    rosto(d, "#a86b45", "#85502f")
    d.rounded_rectangle((9, 5, 22, 13), 5, fill="#a86b45")
    d.line((12, 7, 15, 7), fill="#d09a72")
    d.rectangle((11, 18, 20, 23), fill="#1d1614")
    d.rectangle((13, 20, 18, 20), fill="#c98a70")
    d.rectangle((10, 14, 21, 14), fill="#14151b")
    d.rectangle((10, 14, 14, 17), fill="#14151b")
    d.rectangle((17, 14, 21, 17), fill="#14151b")
    d.point([(11, 15), (18, 15)], fill="#8fa8c8")
    for x, y in ((11, 25), (12, 26), (13, 27), (18, 27), (19, 26), (20, 25)):
        d.rectangle((x, y, x, y + 1), fill="#ffc933")
    d.rectangle((14, 28, 17, 30), fill="#ffc933")
    d.point((14, 28), fill="#fff0a8")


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


# --- papel de parede: so a cor do ceu na hora e, embaixo, uma pizza bem apagada ---

CEUS = [["#2f7fc0", "#4fa3c8", "#7cc0c0"], ["#3f3568", "#8a4a74", "#d0785a"], ["#0f1630", "#1a2548", "#27385f"]]


def papel(quadro):
    faixas = CEUS[quadro]
    im = Image.new("RGBA", (124, 230))
    px = im.load()
    for y in range(230):
        t = min(y / 229, 0.999) * (len(faixas) - 1)
        i = int(t)
        for x in range(124):
            # Pontilhado entre uma cor e outra, como nos jogos antigos
            passo = t - i + ((x + y) % 2 - 0.5) * 0.06
            px[x, y] = (*mistura(faixas[i], faixas[i + 1], max(0, min(1, round(passo * 14) / 14))), 255)
    # A pizza sai pelo canto, so um pouco mais clara que o fundo
    claro = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(claro)
    d.ellipse((38, 140, 168, 270), fill=(255, 255, 255, 14))
    d.ellipse((46, 148, 160, 262), fill=(255, 255, 255, 14))
    for x, y in ((66, 168), (92, 158), (74, 196), (104, 184), (58, 214), (92, 214), (114, 208)):
        d.ellipse((x, y, x + 13, y + 13), fill=(255, 255, 255, 44))
    im.alpha_composite(claro)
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
    "apps": fileira([zipzop(), feirao(), beco(), banco(), lanterna(), ajuda(), metas(), obras()]),
    "contatos": fileira([foto("#ffd0a8", "#e88a6a", mae), foto("#f0c05a", "#b8742a", ze), foto("#a8c8d8", "#5a8298", oswaldo),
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
