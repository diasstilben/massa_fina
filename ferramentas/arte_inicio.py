"""A tela inicial (arte/inicio.png) e o letreiro do jogo (arte/logo.png).
Uso: python arte_inicio.py <pasta_arte>

O desenho e um corte da rua: a pizzaria em cima e o bunker embaixo, com os mesmos
bonecos e moveis do jogo. O I de FINA e um baseado aceso. O lado esquerdo fica livre para o letreiro e o menu."""
import random
import sys
from pathlib import Path
from PIL import Image, ImageDraw

pasta = Path(sys.argv[1])
random.seed(21)
L, A = 456, 256
CHAO = 152  # onde comeca a calcada
TERRA = 170
E = "#14151b"


def cor(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def mistura(a, b, q):
    return tuple(round(x + (y - x) * q) for x, y in zip(cor(a), cor(b)))


def recorte(nome, caixa):
    return Image.open(pasta / f"{nome}.png").convert("RGBA").crop(caixa)


im = Image.new("RGBA", (L, A), "#14152e")
d = ImageDraw.Draw(im)

# --- ceu em faixas, como em pixel art ---
faixas = ["#15163a", "#1f1c4a", "#33245c", "#522c69", "#7a366c", "#a84a66", "#d4685a", "#ee9358"]
for i in range(CHAO):
    q = i / CHAO * (len(faixas) - 1)
    n = min(int(q), len(faixas) - 2)
    # Cinco degraus entre uma cor e outra
    d.line((0, i, L, i), fill=mistura(faixas[n], faixas[n + 1], int((q - n) * 5) / 5))
for _ in range(90):
    x, y = random.randrange(L), int(random.random() ** 1.6 * 74)
    d.point((x, y), fill=random.choice(("#ffffff", "#cfd3ff", "#8f8cc4")))
d.ellipse((396, 14, 420, 38), fill="#f6ecc8")
d.ellipse((390, 11, 413, 34), fill=mistura(faixas[0], faixas[1], 0.8))

# --- o morro, com as janelas acesas ---
for base, altura, tom, luz in ((112, 26, "#4a2a5c", None), (128, 40, "#2f2146", "#ffc861")):
    pontos = [(x, base - altura * (0.55 + 0.45 * (1 - abs((x % 230) - 115) / 115)) + random.randrange(-1, 2)) for x in range(0, L + 8, 8)]
    d.polygon([(0, CHAO), *pontos, (L, CHAO)], fill=tom)
    if luz:
        casas = sorted((random.randrange(-4, L), random.randrange(96, 146)) for _ in range(210))
        for x, y in sorted(casas, key=lambda c: c[1]):
            topo = pontos[min(max(x, 0) // 8, len(pontos) - 1)][1]
            if y < topo + 4:
                continue
            w, h = random.randrange(8, 15), random.randrange(7, 12)
            parede = random.choice(("#5a3550", "#6b3d4e", "#4c3560", "#3f3a64", "#70464a", "#51405a"))
            d.rectangle((x, y - h, x + w, y), fill=parede)
            d.line((x, y - h, x + w, y - h), fill=mistura(parede, "#ffffff", 0.16))
            d.line((x + w, y - h, x + w, y), fill=mistura(parede, "#000000", 0.35))
            for j in range(x + 2, x + w - 2, 4):
                if random.random() < 0.55:
                    d.rectangle((j, y - h + 3, j + 1, y - h + 4), fill=random.choice((luz, "#ffe3a0", "#ff9e4f")))
# Poste com fios
for x in (18, 196):
    d.rectangle((x, 84, x + 2, CHAO), fill="#1a1428")
    d.rectangle((x - 7, 88, x + 9, 89), fill="#1a1428")
for h in (0, 4):
    for x in range(L):
        y = 90 + h + 9 * (1 - ((x % 178) - 89) ** 2 / 89 ** 2)
        d.point((x, int(y)), fill="#1a1428")

# --- a pizzaria ---
PX, PY, PW = 226, 78, 188
d.rectangle((PX - 1, PY - 1, PX + PW + 1, CHAO), fill=E)
for y in range(PY, CHAO, 5):
    for x in range(PX - (4 if (y // 5) % 2 else 0), PX + PW, 9):
        tijolo = random.choice(("#a8503a", "#9c4835", "#b45a40", "#a04c38"))
        d.rectangle((max(x, PX), y, min(x + 7, PX + PW), min(y + 3, CHAO)), fill=tijolo)
# Telhado e chamine
d.rectangle((PX - 6, PY - 9, PX + PW + 6, PY), fill=E)
d.rectangle((PX - 5, PY - 8, PX + PW + 5, PY - 1), fill="#6b3a34")
d.line((PX - 5, PY - 8, PX + PW + 5, PY - 8), fill="#a05a48")
d.rectangle((382, 50, 398, PY - 9), fill=E)
d.rectangle((383, 51, 397, PY - 9), fill="#8a4436")
d.rectangle((380, 48, 400, 52), fill=E)
d.rectangle((381, 49, 399, 51), fill="#b45a40")
# Vitrine, com gente la dentro
VX, VY, VW = 242, 104, 86
d.rectangle((VX - 3, VY - 3, VX + VW + 3, 147), fill=E)
d.rectangle((VX - 2, VY - 2, VX + VW + 2, 146), fill="#6b4226")
d.rectangle((VX, VY, VX + VW, 144), fill="#ffd98a")
d.rectangle((VX, VY, VX + VW, VY + 12), fill="#ffe7b0")
for i, n in enumerate((0, 1, 5)):
    q = recorte("gente", (n * 128, 0, n * 128 + 32, 27))
    im.alpha_composite(q, (VX + 2 + i * 27, 116))
d.rectangle((VX, 137, VX + VW, 144), fill="#c9402f")
for x in range(VX, VX + VW, 8):
    d.rectangle((x, 137, x + 3, 144), fill="#f4ead2")
for x in (VX + 28, VX + 57):
    d.rectangle((x, VY, x + 1, 144), fill="#6b4226")
# Porta
d.rectangle((344, 99, 374, CHAO), fill=E)
d.rectangle((346, 101, 372, CHAO), fill="#2f5b35")
d.rectangle((349, 105, 369, 130), fill="#ffd98a")
d.rectangle((349, 105, 369, 110), fill="#ffe7b0")
d.rectangle((367, 134, 369, 137), fill="#e2c04a")
# Toldo listrado
for i, x in enumerate(range(234, 384, 10)):
    tom = "#d8453a" if i % 2 else "#f4ead2"
    d.polygon([(x + 3, 88), (x + 13, 88), (x + 10, 100), (x, 100)], fill=tom)
    d.pieslice((x, 95, x + 10, 105), 0, 180, fill=mistura(tom, "#000000", 0.12))
d.line((237, 87, 386, 87), fill=E)
# Placa de neon desligada: quem acende e o jogo
d.rectangle((388, 92, 411, 115), fill=E)
d.rectangle((389, 93, 410, 114), fill="#2b1f3a")

# --- calcada e rua ---
d.rectangle((0, CHAO, L, CHAO + 9), fill="#8b8592")
d.line((0, CHAO, L, CHAO), fill="#b7b0ba")
for x in range(6, L, 22):
    d.line((x, CHAO + 1, x - 3, CHAO + 8), fill="#6f6978")
d.rectangle((0, CHAO + 9, L, TERRA), fill="#2e2c3a")
d.line((0, CHAO + 9, L, CHAO + 9), fill="#5c5666")
for x in range(4, L, 26):
    d.rectangle((x, CHAO + 13, x + 11, CHAO + 13), fill="#c9a94a")
# Luz da vitrine e da porta no chao
luz = Image.new("RGBA", (L, A), (0, 0, 0, 0))
ld = ImageDraw.Draw(luz)
ld.polygon([(VX, CHAO), (VX + VW, CHAO), (VX + VW + 10, CHAO + 9), (VX - 10, CHAO + 9)], fill=(255, 210, 120, 95))
ld.polygon([(348, CHAO), (370, CHAO), (376, CHAO + 9), (342, CHAO + 9)], fill=(255, 210, 120, 95))
im.alpha_composite(luz)
im.alpha_composite(recorte("jogador", (0, 0, 32, 44)), (308, CHAO - 34))
im.alpha_composite(recorte("gente", (9 * 128, 3 * 44, 9 * 128 + 32, 4 * 44)), (190, CHAO - 34))

# --- a terra ---
d.rectangle((0, TERRA, L, A), fill="#3a2630")
d.rectangle((0, TERRA, L, TERRA + 4), fill="#4c313a")
d.line((0, TERRA, L, TERRA), fill=E)
for _ in range(150):
    x, y = random.randrange(L), random.randrange(TERRA + 7, A)
    w = random.randrange(2, 7)
    d.rectangle((x, y, x + w, y + random.randrange(1, 3)), fill=random.choice(("#46303a", "#32202a", "#543a42", "#2e1e27")))
for x, y in ((30, 236), (120, 246), (186, 214), (440, 232)):
    d.ellipse((x, y, x + 9, y + 6), fill="#6a5660")
    d.line((x + 2, y + 1, x + 6, y + 1), fill="#8a7680")
# Osso perdido
d.rectangle((66, 247, 78, 248), fill="#d8cfc0")
for x, y in ((64, 245), (64, 248), (78, 245), (78, 248)):
    d.rectangle((x, y, x + 2, y + 2), fill="#d8cfc0")

# --- o bunker ---
BX, BY, BF = 222, 182, 250
d.rectangle((BX - 5, BY - 5, L, BF + 5), fill=E)
d.rectangle((BX - 4, BY - 4, L, BF + 5), fill="#6b6470")
for x in range(BX - 4, L, 16):
    d.line((x, BY - 4, x, BY - 1), fill="#4c4652")
d.rectangle((BX, BY, L, BF), fill="#2d2636")
for y in range(BY, BF - 10, 8):
    for x in range(BX + (6 if (y // 8) % 2 else 0), L, 12):
        d.point([(x, y + 1), (x, y + 3), (x, y + 5)], fill="#393144")
    d.line((BX, y, L, y), fill="#352d40")
d.rectangle((BX, BF - 11, L, BF), fill="#4a3f4e")
d.line((BX, BF - 11, L, BF - 11), fill="#5f5264")
# O buraco do alcapao, com a escada ate em cima
d.rectangle((BX + 5, TERRA, BX + 27, BY + 1), fill=E)
d.rectangle((BX + 6, TERRA + 1, BX + 26, BY + 1), fill="#1d1724")
escada = recorte("escada", (0, 0, 32, 64))
im.alpha_composite(escada, (BX, 182))
im.alpha_composite(escada.crop((0, 12, 32, 26)), (BX, 171))
im.alpha_composite(recorte("lavadora", (0, 0, 32, 48)), (BX + 27, 197))
im.alpha_composite(recorte("tanque", (0, 0, 32, 48)), (BX + 54, 197))
# Lampadas roxas em cima das plantas
brilho = Image.new("RGBA", (L, A), (0, 0, 0, 0))
bd = ImageDraw.Draw(brilho)
for i in range(4):
    x = BX + 118 + i * 32
    for passo in range(5):
        bd.polygon([(x - 8, BY + 5), (x + 8, BY + 5), (x + 17 - passo * 2, BF - 6), (x - 17 + passo * 2, BF - 6)], fill=(214, 120, 255, 12 + passo * 9))
im.alpha_composite(brilho)
plantas = Image.open(pasta / "plantas.png").convert("RGBA")
for i, (tipo, idade) in enumerate(((0, 3), (2, 3), (3, 3), (4, 3))):
    x = BX + 118 + i * 32
    d.rectangle((x - 9, BY + 1, x + 9, BY + 4), fill=E)
    d.rectangle((x - 8, BY + 3, x + 8, BY + 4), fill="#f0b8ff")
    for quadro in (2, 3 + tipo * 4 + idade):
        im.alpha_composite(plantas.crop((quadro * 32, 0, quadro * 32 + 32, 48)), (x - 16, 198))
im.alpha_composite(recorte("jogador_bunker", (0, 2 * 44, 32, 3 * 44)), (BX + 80, 205))
im.convert("RGB").save(pasta / "inicio.png")

# --- letreiro ---
LETRAS = {
    "M": ("#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"),
    "A": (".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"),
    "S": (".####", "#....", "#....", ".###.", "....#", "....#", "####."),
    "F": ("#####", "#....", "#....", "####.", "#....", "#....", "#...."),
    "I": ("...",) * 7,  # o lugar do baseado
    "N": ("#...#", "##..#", "#.#.#", "#.#.#", "#..##", "#...#", "#...#"),
}
G = 5  # tamanho de cada quadradinho


def palavra(texto):
    """Mascara com as letras."""
    largura = sum(len(LETRAS[c][0]) + 1 for c in texto) - 1
    m = Image.new("L", (largura * G, 7 * G), 0)
    md, x = ImageDraw.Draw(m), 0
    for c in texto:
        for j, linha in enumerate(LETRAS[c]):
            for i, q in enumerate(linha):
                if q == "#":
                    md.rectangle(((x + i) * G, j * G, (x + i + 1) * G - 1, (j + 1) * G - 1), fill=255)
        x += len(LETRAS[c][0]) + 1
    return m


logo = Image.new("RGBA", (168, 98), (0, 0, 0, 0))
mascara = Image.new("L", logo.size, 0)
for texto, onde in (("MASSA", (8, 8)), ("FINA", (8, 50))):
    mascara.paste(palavra(texto), onde)
# Queijo escorrendo de algumas letras
md = ImageDraw.Draw(mascara)
for x, y, h in ((11, 43, 4), (100, 43, 3), (131, 43, 5), (10, 85, 5), (69, 85, 4), (109, 85, 6)):
    md.rectangle((x, y, x + 2, y + h), fill=255)
    md.point((x + 1, y + h + 1), fill=255)


def engrossar(m, n):
    fora = m.copy()
    for i in range(-n, n + 1):
        for j in range(-n, n + 1):
            if abs(i) + abs(j) <= n + 1:
                fora.paste(255, (i, j), m)
    return fora


contorno = engrossar(mascara, 3)
logo.paste(cor("#14151b") + (255,), (0, 4), contorno)
logo.paste(cor("#a32f2a") + (255,), (0, 0), contorno)
logo.paste(cor("#5e1a22") + (255,), (0, 2), mascara)
rampa = Image.new("RGBA", logo.size)
rd = ImageDraw.Draw(rampa)
for y in range(logo.height):
    q = ((y - 8) % 42) / 36
    rd.line((0, y, logo.width, y), fill=mistura("#fff0a8", "#f59a2c", min(int(q * 6) / 5, 1)))
logo.paste(rampa, (0, 0), mascara)
# Brilho na borda de cima de cada letra
px, mk = logo.load(), mascara.load()
for x in range(logo.width):
    for y in range(1, logo.height):
        if mk[x, y] and not mk[x, y - 1]:
            px[x, y] = (255, 252, 226, 255)
# O baseado em pe: mais gordo em cima, com a brasa, e a piteira embaixo
BX, BY, ALTO = 45, 47, 39
beque = Image.new("RGBA", logo.size, (0, 0, 0, 0))
bd = ImageDraw.Draw(beque)
for i in range(ALTO):
    y, meio = BY + i, 6 - i * 4 // ALTO
    if i < 4:  # brasa
        cores = ("#ffe27a", "#ff9a2e", "#e8481f") if i < 2 else ("#ff9a2e", "#e8481f", "#a32a18")
        meio -= 2 - min(i, 2)
    elif i < 6:  # cinza
        cores = ("#b9b4b0", "#8a8584", "#5d5858")
    elif i >= ALTO - 8:  # piteira
        cores = ("#e8b878", "#cf9650", "#a06c34")
    else:
        cores = ("#fffdf2", "#f1ead6", "#c9bea2")
        if (i + 2) % 9 == 0:  # dobra da seda
            cores = ("#e6dcc2", "#d8cdb0", "#b3a789")
    bd.line((BX - meio, y, BX + meio, y), fill=cores[1])
    bd.line((BX - meio, y, BX - meio + 1, y), fill=cores[0])
    bd.line((BX + meio - 1, y, BX + meio, y), fill=cores[2])
for x, y in ((44, 58), (46, 63), (43, 67), (46, 71)):  # a erva aparecendo pela seda
    bd.point([(x, y), (x + 1, y)], fill="#a9b98a")
borda = engrossar(beque.getchannel("A").point(lambda v: 255 if v else 0), 2)
logo.paste(cor("#14151b") + (255,), (0, 3), borda)
logo.paste(cor("#2a1a1e") + (255,), (0, 0), borda)
logo.alpha_composite(beque)
pizza = recorte("pizzas", (32, 0, 64, 32)).resize((48, 48), 0)
logo.alpha_composite(pizza, (118, 43))
logo.save(pasta / "logo.png")
print("tela inicial pronta")
