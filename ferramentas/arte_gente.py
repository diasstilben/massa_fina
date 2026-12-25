"""Junta as pessoas de arte_gente_3d.gd nas imagens do jogo, e desenha as pizzas prontas.
Uso: python arte_gente.py <pasta_arte> <pasta com os renders>

gente.png e jogador*.png: quadros de 96x132, que aparecem com 32x44. Cada pessoa ocupa 4
colunas (os passos), e as linhas sao os lados: baixo, cima, esquerda, direita.
retratos.webp: 320x360 cada, 8 por linha, na ordem de GENTE em arte_gente_3d.gd e, no fim, o
personagem de costas nas tres roupas.
contatos.png: 5 fotos de 96x96, na ordem de Celular.CONTATOS."""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

pasta, renders = Path(sys.argv[1]), Path(sys.argv[2])
E = (36, 26, 28, 255)
PESSOAS, PERSONAGEM, RETRATOS = 25, 25, 30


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


def reduzir(im, w, h):
    """Diminui sem deixar a borda escura: a cor pesa conforme a transparencia."""
    a = np.asarray(im.convert("RGBA")).astype(np.float32) / 255
    a[..., :3] *= a[..., 3:]
    f = a.reshape(h, a.shape[0] // h, w, a.shape[1] // w, 4).mean((1, 3))
    f[..., :3] /= np.maximum(f[..., 3:], 1e-4)
    return Image.fromarray((f.clip(0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")


def folha_de(n):
    """Os 16 quadros de uma pessoa, com a sombra no chao e um contorno suave."""
    corpo = reduzir(Image.open(renders / f"folha_{n:02d}.png"), 384, 528)
    chao = Image.new("L", corpo.size, 0)
    d = ImageDraw.Draw(chao)
    for x in range(4):
        for y in range(4):
            d.ellipse((x * 96 + 20, y * 132 + 108, x * 96 + 78, y * 132 + 127), fill=120)
    chao = chao.filter(ImageFilter.GaussianBlur(3))
    borda = corpo.getchannel("A").filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(0.8)).point(lambda v: int(v * 0.62))
    fim = Image.new("RGBA", corpo.size, (0, 0, 0, 0))
    fim.paste((10, 7, 10, 255), mask=chao)
    fim.putalpha(chao)
    escuro = Image.new("RGBA", corpo.size, (22, 15, 18, 255))
    escuro.putalpha(borda)
    fim.alpha_composite(escuro)
    fim.alpha_composite(corpo)
    return fim


gente = Image.new("RGBA", (PESSOAS * 384, 528), (0, 0, 0, 0))
for n in range(PESSOAS):
    gente.paste(folha_de(n), (n * 384, 0))
gente.save(pasta / "gente.png", optimize=True)
for n, nome in enumerate(("jogador", "jogador_casa", "jogador_bunker")):
    folha_de(PERSONAGEM + n).save(pasta / f"{nome}.png", optimize=True)

arquivos = [f"rosto_{n:02d}.png" for n in range(RETRATOS)] + [f"costas_{PERSONAGEM + n:02d}.png" for n in range(3)]
rostos = [reduzir(Image.open(renders / a), 320, 360) for a in arquivos]
folha_r = Image.new("RGBA", (8 * 320, (len(rostos) + 7) // 8 * 360), (0, 0, 0, 0))
for n, im in enumerate(rostos):
    folha_r.paste(im, (n % 8 * 320, n // 8 * 360))
folha_r.save(pasta / "retratos.webp", quality=92, method=6)


def foto(cima, baixo, quem):
    """Retrato redondo sobre um fundo em degrade. quem: lista de (pessoa, x, y, tamanho)."""
    im = Image.new("RGBA", (192, 192))
    a, b = (np.array([int(c[i:i + 2], 16) for i in (1, 3, 5)]) for c in (cima, baixo))
    for y in range(192):
        im.paste(tuple(int(v) for v in a + (b - a) * y / 191) + (255,), (0, y, 192, y + 1))
    for n, x, y, t in quem:
        im.alpha_composite(rostos[n].resize((t, t * 9 // 8), Image.LANCZOS), (x, y))
    m = Image.new("L", (192, 192), 0)
    ImageDraw.Draw(m).ellipse((2, 2, 189, 189), fill=255)
    im.putalpha(m)
    return im.resize((96, 96), Image.LANCZOS)


fotos = [foto("#ffd0a8", "#e88a6a", [(28, -14, -2, 220)]), foto("#8a5ab8", "#4a2a70", [(12, -10, 6, 212)]), foto("#a8c8d8", "#5a8298", [(29, -14, -2, 220)]),
         foto("#f0c0d8", "#a8688c", [(14, -14, 6, 220)]), foto("#f2dc9a", "#c89a4a", [(29, -26, 16, 140), (28, 74, 22, 140), (26, 22, 66, 150)])]
folha_c = Image.new("RGBA", (96 * len(fotos), 96), (0, 0, 0, 0))
for n, im in enumerate(fotos):
    folha_c.paste(im, (n * 96, 0))
folha_c.save(pasta / "contatos.png")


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
print(PESSOAS, "pessoas e", len(pizzas), "pizzas")
