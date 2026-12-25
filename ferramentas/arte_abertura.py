"""As quatro cenas de quem comeca um jogo novo (arte/abertura.png), uma embaixo da outra.
Uso: python arte_abertura.py <pasta_arte>

O que se mexe (o relogio, a mosca, os papeis e o Ze) e desenhado por scripts/tela_abertura.gd."""
import json
import random
import sys
from pathlib import Path
from PIL import Image, ImageDraw

pasta = Path(sys.argv[1])
random.seed(7)
L, A = 304, 128
CHAO = 104
E = "#14151b"
atlas = json.loads((Path(__file__).parent / "atlas.json").read_text())
folha = Image.open(pasta / "tiles.png").convert("RGBA")


def cor(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def mistura(a, b, q):
    return tuple(round(x + (y - x) * q) for x, y in zip(cor(a), cor(b)))


def azulejo(im, nome, x, y):
    c, l = atlas[nome][:2]
    im.alpha_composite(folha.crop((c * 32, l * 32, c * 32 + 32, l * 32 + 32)), (x, y))


def ceu(d, faixas):
    for i in range(CHAO):
        q = i / CHAO * (len(faixas) - 1)
        n = min(int(q), len(faixas) - 2)
        d.line((0, i, L, i), fill=mistura(faixas[n], faixas[n + 1], int((q - n) * 5) / 5))


def morro(d, paredes, luz, tom):
    pontos = [(x, 82 - 26 * (0.5 + 0.5 * (1 - abs((x + 60) % 200 - 100) / 100)) + random.randrange(-1, 2)) for x in range(0, L + 8, 8)]
    d.polygon([(0, CHAO), *pontos, (L, CHAO)], fill=tom)
    for x, y in sorted(((random.randrange(-4, L), random.randrange(58, 102)) for _ in range(150)), key=lambda c: c[1]):
        if y < pontos[min(max(x, 0) // 8, len(pontos) - 1)][1] + 6:
            continue
        w, h = random.randrange(8, 15), random.randrange(7, 12)
        parede = random.choice(paredes)
        d.rectangle((x, y - h, x + w, y), fill=parede)
        d.line((x, y - h, x + w, y - h), fill=mistura(parede, "#ffffff", 0.2))
        for j in range(x + 2, x + w - 2, 4):
            d.rectangle((j, y - h + 3, j + 1, y - h + 4), fill=luz if random.random() < 0.5 else mistura(parede, "#000000", 0.45))


def fachada(im, d, x0, noite):
    """A pizzaria de frente, com 124 de largura."""
    escuro = 0.5 if noite else 0.0
    tijolos = [mistura(t, "#1a1430", escuro) for t in ("#a8503a", "#9c4835", "#b45a40", "#a04c38")]
    x1, topo = x0 + 124, 38
    d.rectangle((x0 - 1, topo - 1, x1 + 1, CHAO), fill=E)
    for y in range(topo, CHAO, 5):
        for x in range(x0 - (4 if (y // 5) % 2 else 0), x1, 9):
            d.rectangle((max(x, x0), y, min(x + 7, x1), min(y + 3, CHAO)), fill=random.choice(tijolos))
    d.rectangle((x0 - 5, topo - 7, x1 + 5, topo), fill=E)
    d.rectangle((x0 - 4, topo - 6, x1 + 4, topo - 1), fill=mistura("#6b3a34", "#1a1430", escuro))
    # Vitrine e porta
    vidro = "#2a2740" if noite else "#9fd4e0"
    d.rectangle((x0 + 9, 68, x0 + 71, 100), fill=E)
    d.rectangle((x0 + 11, 70, x0 + 69, 98), fill=vidro)
    for k in range(3):
        d.line((x0 + 18 + k * 20, 94, x0 + 28 + k * 20, 74), fill=mistura(vidro, "#ffffff", 0.12 if noite else 0.5), width=2)
    d.rectangle((x0 + 39, 70, x0 + 40, 98), fill="#6b4226")
    d.rectangle((x0 + 82, 66, x0 + 110, CHAO), fill=E)
    d.rectangle((x0 + 84, 68, x0 + 108, CHAO), fill=mistura("#2f5b35", "#1a1430", escuro))
    d.rectangle((x0 + 87, 72, x0 + 105, 90), fill=vidro)
    d.rectangle((x0 + 103, 94, x0 + 105, 97), fill="#e2c04a")
    # Toldo
    for i, x in enumerate(range(x0 + 2, x0 + 116, 10)):
        tom = "#d8453a" if i % 2 else "#f4ead2"
        d.polygon([(x + 3, 56), (x + 13, 56), (x + 10, 65), (x, 65)], fill=mistura(tom, "#1a1430", escuro))
        d.pieslice((x, 60, x + 10, 70), 0, 180, fill=mistura(tom, "#1a1430", escuro + 0.12))
    placa = Image.new("RGBA", (96, 32), (0, 0, 0, 0))
    for k in range(3):
        azulejo(placa, f"placa_mf_{k}_0", k * 32, 0)
    if noite:
        apagada = Image.new("RGBA", placa.size, (20, 16, 44, 150))
        placa.paste(Image.alpha_composite(placa, apagada), (0, 0), placa)
    im.alpha_composite(placa, (x0 + 14, 31))


def calcada(d, tom, risco, rua):
    d.rectangle((0, CHAO, L, CHAO + 10), fill=tom)
    d.line((0, CHAO, L, CHAO), fill=mistura(tom, "#ffffff", 0.35))
    for x in range(6, L, 22):
        d.line((x, CHAO + 1, x - 3, CHAO + 9), fill=risco)
    d.rectangle((0, CHAO + 11, L, A), fill=rua)
    for x in range(4, L, 26):
        d.rectangle((x, 121, x + 11, 122), fill="#c9a94a")


def inauguracao():
    im = Image.new("RGBA", (L, A), E)
    d = ImageDraw.Draw(im)
    ceu(d, ["#4fb0e0", "#7cc9ea", "#a9dff0", "#d6f0ee"])
    d.ellipse((24, 12, 48, 36), fill="#ffe98a")
    d.ellipse((27, 15, 45, 33), fill="#fff6c8")
    for x, y in ((70, 20), (238, 14), (276, 34)):
        for a, b, r in ((0, 4, 8), (10, 0, 11), (22, 4, 8)):
            d.ellipse((x + a, y + b, x + a + r * 2, y + b + r), fill="#ffffff")
    morro(d, ("#d9896a", "#e0b070", "#86b09a", "#c9778a", "#8fa4cf", "#e3cf9a"), "#5a7f94", "#6f9a68")
    fachada(im, d, 92, False)
    calcada(d, "#b9b4b0", "#928d8c", "#55535f")
    # Bandeirinhas de poste a poste
    for x in (30, 272):
        d.rectangle((x, 5, x + 2, CHAO), fill="#5a4438")
    cores = ("#e2473a", "#ffd35a", "#3f8fd0", "#5cba5a", "#f08ac0")
    for x in range(32, 272):
        y = 6 + 14 * (1 - ((x - 152) / 120) ** 2)
        d.point((x, int(y)), fill="#3a2a2a")
        if x % 9 == 0:
            y = int(y) + 1
            d.polygon([(x, y), (x + 6, y), (x + 6, y + 7), (x + 3, y + 4), (x, y + 7)], fill=cores[x // 9 % 5])
    # Baloes na porta
    for x, y, c in ((164, 82, "#e2473a"), (171, 77, "#ffd35a"), (207, 80, "#3f8fd0"), (214, 84, "#f08ac0")):
        d.line((x + 4, y + 9, x + 4, CHAO), fill="#e8e2d6")
        d.ellipse((x, y, x + 8, y + 10), fill=c)
        d.point((x + 2, y + 3), fill="#ffffff")
    im.alpha_composite(Image.open(pasta / "jogador.png").convert("RGBA").crop((0, 0, 96, 132)).resize((32, 44), Image.LANCZOS), (129, 72))
    return im


def as_moscas():
    im = Image.new("RGBA", (L, A), "#5b4a44")
    for x in range(10):
        azulejo(im, f"frente{'01' if x else '11'}", x * 32, 0)
        for y in range(3):
            azulejo(im, f"salao{(x * 3 + y * 5) % 4}", x * 32, 32 + y * 32)
    sombra = Image.new("RGBA", (L, 10), (20, 12, 20, 70))
    im.alpha_composite(sombra, (0, 32))
    azulejo(im, "quadro", 200, 0)
    for x, y in ((14, 62), (118, 62)):
        azulejo(im, "cadeira_e", x, y)
        azulejo(im, "mesa", x + 30, y)
        azulejo(im, "cadeira_d", x + 60, y)
    azulejo(im, "vaso", 2, 24)
    azulejo(im, "m_papel", 92, 92)
    # O dono, debrucado no balcao
    im.alpha_composite(Image.open(pasta / "jogador.png").convert("RGBA").crop((0, 0, 96, 132)).resize((32, 44), Image.LANCZOS), (244, 30))
    for x in (222, 254):
        azulejo(im, "balcao", x, 56)
    azulejo(im, "caixa", 286, 56)
    d = ImageDraw.Draw(im)
    # Teia no canto
    for x, y in ((26, 2), (20, 14), (4, 22)):
        d.line((0, 0, x, y), fill="#d8d4dc")
    for r in (9, 16):
        d.line((r, 1, int(r * 0.8), int(r * 0.6)), fill="#c4bfca")
        d.line((int(r * 0.8), int(r * 0.6), 2, r), fill="#c4bfca")
    im.alpha_composite(Image.new("RGBA", (L, A), (40, 34, 70, 60)))
    return im


def as_contas():
    im = Image.new("RGBA", (L, A), "#5a3b26")
    d = ImageDraw.Draw(im)
    for i, y in enumerate(range(0, A, 16)):
        tom = ("#6a452b", "#644028", "#704a2f")[i % 3]
        d.rectangle((0, y, L, y + 14), fill=tom)
        d.line((0, y, L, y), fill=mistura(tom, "#ffffff", 0.1))
        d.line((0, y + 15, L, y + 15), fill="#3f281a")
        for _ in range(7):
            x = random.randrange(L)
            v = y + random.randrange(3, 13)
            d.line((x, v, x + random.randrange(8, 30), v), fill=mistura(tom, "#000000", 0.12))
    # Xicara de cafe com a marca do fundo
    d.ellipse((262, 10, 286, 34), outline="#4a2f1e", width=2)
    d.ellipse((268, 86, 298, 116), fill="#3a2418")
    d.ellipse((266, 83, 296, 113), fill="#e8e2d6")
    d.ellipse((270, 87, 292, 109), fill="#c9c2b4")
    d.ellipse((272, 89, 290, 107), fill="#4a2a18")
    # A luz fica so no meio
    luz = Image.new("RGBA", (L, A), (0, 0, 0, 0))
    ld = ImageDraw.Draw(luz)
    ld.rectangle((0, 0, L, A), fill=(18, 12, 34, 150))
    for passo in range(6):
        ld.ellipse((20 + passo * 14, -50 + passo * 12, L - 20 - passo * 14, A + 50 - passo * 12), fill=(18, 12, 34, 125 - passo * 24))
    im.alpha_composite(luz)
    return im


def de_olho():
    im = Image.new("RGBA", (L, A), E)
    d = ImageDraw.Draw(im)
    ceu(d, ["#0f1030", "#17173d", "#251e4c", "#3a2857"])
    for _ in range(60):
        d.point((random.randrange(L), random.randrange(56)), fill=random.choice(("#ffffff", "#cfd3ff", "#8f8cc4")))
    d.ellipse((30, 10, 50, 30), fill="#f6ecc8")
    d.ellipse((25, 7, 45, 27), fill=mistura("#0f1030", "#17173d", 0.6))
    morro(d, ("#33264a", "#3b2a4c", "#2c2546", "#402d4a"), "#ffc861", "#221a3a")
    fachada(im, d, 154, True)
    calcada(d, "#565066", "#453f55", "#22202e")
    # O poste ilumina a calcada; o Ze fica na beira da luz
    luz = Image.new("RGBA", (L, A), (0, 0, 0, 0))
    ld = ImageDraw.Draw(luz)
    for passo in range(4):
        ld.polygon([(104, 34), (112, 34), (142 - passo * 5, CHAO + 9), (74 + passo * 5, CHAO + 9)], fill=(255, 214, 130, 26 + passo * 16))
    im.alpha_composite(luz)
    d.rectangle((106, 30, 109, CHAO + 2), fill="#15121f")
    d.rectangle((100, 28, 115, 33), fill="#15121f")
    d.rectangle((102, 33, 113, 34), fill="#ffe9a8")
    return im


tudo = Image.new("RGB", (L, A * 4))
for i, cena in enumerate((inauguracao, as_moscas, as_contas, de_olho)):
    tudo.paste(cena().convert("RGB"), (0, i * A))
tudo.save(pasta / "abertura.png")
print("abertura pronta")
