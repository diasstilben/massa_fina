"""O que fica no bunker e o alcapao que leva ate ele. Uso: python arte_bunker.py <pasta_arte> [copia ampliada]

plantas.png tem 23 quadros de 32x48: lugar sem canteiro, terra seca, terra molhada e
as quatro idades de cada uma das cinco plantas (que vao por cima da terra)."""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

pasta = Path(sys.argv[1])
E = (36, 26, 28, 255)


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


def alcapao():
    im, d = novo(32, 32)
    d.rectangle((2, 4, 29, 29), fill="#6b4a2e")
    for x in (9, 16, 23):
        d.line((x, 4, x, 29), fill="#46301f")
    d.rectangle((2, 4, 29, 5), fill="#94683f")
    for y in (9, 23):
        d.rectangle((3, y, 28, y + 2), fill="#59616e")
        for x in (5, 26):
            d.point((x, y + 1), fill="#c3ccd4")
    d.ellipse((12, 13, 19, 20), outline="#d5dadb", width=2)
    return contornar(im)


def escada():
    im, d = novo(32, 64)
    # o buraco por onde entra a luz la de cima
    d.rectangle((3, 1, 28, 8), fill="#e8cf96")
    d.rectangle((3, 1, 28, 3), fill="#fff0c4")
    for x in (7, 22):
        d.rectangle((x, 3, x + 2, 60), fill="#8d99a6")
        d.line((x, 3, x, 60), fill="#c3ccd4")
    for y in range(10, 60, 8):
        d.rectangle((9, y, 22, y + 2), fill="#aab4bf")
        d.line((9, y + 2, 22, y + 2), fill="#66707c")
    return contornar(im)


def tanque():
    im, d = novo(32, 48)
    d.rectangle((5, 38, 8, 45), fill="#59616e")
    d.rectangle((23, 38, 26, 45), fill="#59616e")
    d.rounded_rectangle((3, 8, 28, 39), 5, fill="#2f6fb5")
    d.rectangle((6, 11, 8, 36), fill="#6ea7de")
    d.rectangle((24, 11, 27, 36), fill="#234f82")
    d.ellipse((3, 3, 28, 13), fill="#4b8bcf")
    d.ellipse((7, 5, 24, 11), fill="#9ad4f2")
    for y in (19, 29):
        d.line((3, y, 28, y), fill="#234f82")
    d.rectangle((14, 33, 18, 36), fill="#d8b34c")
    d.rectangle((15, 36, 17, 40), fill="#a8842c")
    return contornar(im)


def mesa():
    im, d = novo(64, 40)
    for x in (4, 55):
        d.rectangle((x, 22, x + 4, 37), fill="#46301f")
    d.rectangle((2, 9, 61, 21), fill="#94683f")
    d.rectangle((2, 21, 61, 27), fill="#6b4a2e")
    d.line((2, 9, 61, 9), fill="#b98653")
    # balanca, papel pardo, barbante e um pacote
    d.rectangle((6, 11, 19, 17), fill="#59616e")
    d.ellipse((6, 5, 19, 11), fill="#c3ccd4")
    d.rectangle((9, 13, 16, 15), fill="#7fe08a")
    d.polygon([(24, 11), (39, 10), (41, 18), (25, 19)], fill="#cfa877")
    d.line((26, 14, 39, 13), fill="#a9824f")
    d.rectangle((46, 6, 58, 17), fill="#b88a55")
    d.rectangle((51, 6, 53, 17), fill="#d5dadb")
    d.line((46, 11, 58, 11), fill="#d5dadb")
    return contornar(im)


def estante():
    im, d = novo(32, 48)
    d.rectangle((3, 3, 28, 44), fill="#3b4048")
    for y in (4, 17, 30, 43):
        d.rectangle((2, y, 29, y + 2), fill="#7d8794")
        d.line((2, y, 29, y), fill="#aab4bf")
    d.rectangle((2, 3, 4, 45), fill="#66707c")
    d.rectangle((27, 3, 29, 45), fill="#66707c")
    for x, y in ((7, 23), (17, 23), (8, 36)):
        d.rectangle((x, y, x + 7, y + 6), fill="#b88a55")
        d.line((x + 3, y, x + 3, y + 6), fill="#d5dadb")
    d.rectangle((18, 9, 24, 16), fill="#3f8f7c")
    return contornar(im)


def lavadora():
    im, d = novo(32, 48)
    d.rounded_rectangle((3, 10, 28, 44), 3, fill="#dfe5ea")
    d.rectangle((25, 13, 28, 43), fill="#aeb9c3")
    d.rectangle((4, 11, 27, 16), fill="#b7c2cc")
    d.rectangle((6, 12, 13, 14), fill="#f6f8fa")
    for x, cor in ((17, "#6fcf6a"), (20, "#ffd35a"), (23, "#ff5f4c")):
        d.rectangle((x, 13, x + 1, 14), fill=cor)
    d.ellipse((6, 19, 25, 38), fill="#8f9ca8")
    d.ellipse((8, 21, 23, 36), fill="#27465e")
    d.line((11, 27, 14, 24), fill="#8fd0dc")
    d.rectangle((4, 41, 27, 43), fill="#b7c2cc")
    return contornar(im)


def quadro_de_luz():
    # A alavanca e a luzinha sao desenhadas pelo jogo
    im, d = novo(32, 48)
    d.line((15, 0, 15, 6), fill="#6d6f7c", width=2)
    d.rounded_rectangle((6, 6, 25, 28), 2, fill="#8f9ca8")
    d.rectangle((7, 7, 24, 8), fill="#c3ccd4")
    d.rectangle((8, 10, 23, 26), fill="#5b6672")
    d.rectangle((9, 10, 17, 26), fill="#39424c")
    d.polygon([(21, 16), (19, 20), (21, 20), (19, 25), (23, 19), (21, 19), (22, 16)], fill="#ffd35a")
    return contornar(im)


def terra(cor, luz, escura):
    im, d = novo(32, 48)
    d.rounded_rectangle((1, 20, 30, 45), 3, fill="#7a5233")
    d.rectangle((1, 38, 30, 45), fill="#5a3b25")
    d.line((3, 20, 28, 20), fill="#a87449")
    d.rectangle((4, 23, 27, 37), fill=cor)
    for x, y in ((6, 25), (13, 28), (20, 24), (24, 31), (9, 33), (17, 34)):
        d.rectangle((x, y, x + 2, y), fill=luz)
        d.rectangle((x + 1, y + 2, x + 3, y + 2), fill=escura)
    return contornar(im)


def lugar():
    im, d = novo(32, 48)
    for x in range(2, 30, 6):
        d.line((x, 21, x + 2, 21), fill="#8d99ae")
        d.line((x, 44, x + 2, 44), fill="#8d99ae")
    for y in range(21, 44, 6):
        d.line((2, y, 2, y + 2), fill="#8d99ae")
        d.line((30, y, 30, y + 2), fill="#8d99ae")
    d.rectangle((12, 31, 20, 33), fill="#8d99ae")
    d.rectangle((15, 28, 17, 36), fill="#8d99ae")
    return im


# caule, folha, luz da folha, botao e luz do botao: Prensado, Soltinho, Flor, Gringa e Gorila Roxo
TIPOS = [
    ("#3c6b2c", "#4f9a3a", "#8ed06a", "#ef7fc0", "#ffd0ea"),
    ("#4d7a3a", "#6fb35a", "#b8e69a", "#f4f1e0", "#ffffff"),
    ("#26552f", "#2f7a3c", "#5fb866", "#f0802c", "#ffc48a"),
    ("#5d7a26", "#7fb03a", "#c4e272", "#f2c02c", "#fff0a0"),
    ("#3d2460", "#6d3fa8", "#b98cf0", "#f08a3c", "#ffd0a0"),
]
REDONDAS = (2, 4)  # folha larga; as outras sao de ponta


def folha(d, x, y, lado, tam, tipo):
    _, cor, luz, _, _ = TIPOS[tipo]
    if tipo in REDONDAS:  # larga e redonda
        d.ellipse((min(x, x + lado * tam), y - tam // 2 - 1, max(x, x + lado * tam), y + 2), fill=cor)
    else:
        d.polygon([(x, y), (x + lado * tam, y - tam // 2 - 1), (x + lado * (tam - 1), y + 1)], fill=cor)
    d.line((x, y, x + lado * (tam - 1), y - tam // 2), fill=luz)


def planta(tipo, idade):
    im, d = novo(32, 48)
    base = 32
    altura = ((5, 12, 20, 27), (5, 11, 18, 25), (5, 10, 17, 23), (5, 13, 22, 29), (6, 13, 22, 29))[tipo][idade]
    d.line((16, base, 16, base - altura), fill=TIPOS[tipo][0], width=2)
    y = base - 3
    while y > base - altura:
        tam = max(3, min(4 + idade * 3 + (tipo in REDONDAS), (y - (base - altura)) // 2 + (5 if tipo in REDONDAS else 3)))
        folha(d, 16, y, -1, tam, tipo)
        folha(d, 17, y - 1, 1, tam, tipo)
        y -= 4 if tipo in REDONDAS else 5
    folha(d, 16, base - altura + 1, -1, 3 + idade, tipo)
    folha(d, 17, base - altura + 1, 1, 3 + idade, tipo)
    if idade == 3:  # os botoes mostram que esta no ponto
        topo = base - altura - 2
        for x, y in ((14, topo), (18, topo + 4), (9, topo + 11), (22, topo + 12), (12, topo + 18), (20, topo + 19)):
            d.ellipse((x, y, x + 3, y + 3), fill=TIPOS[tipo][3])
            d.point((x + 1, y + 1), fill=TIPOS[tipo][4])
    return contornar(im)


def bau_sementes():
    im, d = novo(32, 40)
    d.rounded_rectangle((2, 12, 29, 20), 3, fill="#4f8a45")
    d.line((4, 13, 27, 13), fill="#8ed06a")
    d.rectangle((2, 20, 29, 36), fill="#3a6b35")
    for x in (6, 23):
        d.rectangle((x, 12, x + 2, 36), fill="#7d8794")
    d.rectangle((2, 19, 29, 20), fill="#244a22")
    d.rectangle((13, 18, 18, 24), fill="#d8b34c")
    d.point([(15, 21), (16, 21), (15, 22)], fill="#5a4413")
    d.ellipse((10, 26, 15, 33), fill="#c9e59a")
    d.ellipse((17, 27, 21, 33), fill="#c9e59a")
    return contornar(im)


def bau_bunker():
    """O baú do jogador: verde de quartel, com cantoneiras e cadeado."""
    im, d = novo(32, 40)
    d.rounded_rectangle((2, 13, 29, 21), 3, fill="#747a56")
    d.line((4, 14, 27, 14), fill="#a3a97e")
    d.rectangle((2, 21, 29, 36), fill="#5a5f42")
    d.rectangle((2, 33, 29, 36), fill="#474b33")
    d.rectangle((2, 20, 29, 21), fill="#33361f")
    for x in (2, 26):
        d.rectangle((x, 14, x + 3, 17), fill="#8d99a6")
        d.rectangle((x, 32, x + 3, 36), fill="#8d99a6")
        d.point((x + 1, 34), fill="#d5dadb")
    # Estrela pintada na frente e o cadeado
    d.polygon([(8, 25), (9, 28), (12, 28), (10, 30), (11, 33), (8, 31), (5, 33), (6, 30), (4, 28), (7, 28)], fill="#c9cba8")
    d.rectangle((14, 19, 19, 25), fill="#d8b34c")
    d.line((14, 19, 19, 19), fill="#f5dc8a")
    d.point([(16, 22), (17, 22), (16, 23)], fill="#5a4413")
    d.rectangle((22, 26, 26, 27), fill="#33361f")
    return contornar(im)


def caixa_provas():
    """Fica na delegacia: papelao, fita vermelha e a etiqueta."""
    im, d = novo(32, 36)
    d.polygon([(3, 12), (7, 6), (24, 6), (28, 12)], fill="#8f6437")
    d.rectangle((9, 7, 13, 11), fill="#f4f1e6")
    d.rectangle((16, 5, 21, 11), fill="#5a7394")
    d.line((17, 5, 17, 11), fill="#8fb0d0")
    d.rectangle((3, 12, 28, 33), fill="#c08a4e")
    d.rectangle((24, 12, 28, 33), fill="#9d6c38")
    d.line((3, 12, 28, 12), fill="#e0b27a")
    d.rectangle((3, 16, 28, 21), fill="#c9372c")
    for x in range(4, 28, 5):
        d.line((x, 21, x + 3, 16), fill="#f4f1e6")
    d.rectangle((8, 24, 21, 31), fill="#f4f1e6")
    d.line((10, 26, 19, 26), fill="#5a4a4a")
    d.line((10, 28, 16, 28), fill="#5a4a4a")
    return contornar(im)


plantas = [lugar(), terra("#6e4d36", "#8f6a4c", "#543824"), terra("#3f2a20", "#5b4030", "#2a1b15")] + [planta(t, i) for t in range(5) for i in range(4)]
folha_p = Image.new("RGBA", (32 * len(plantas), 48), (0, 0, 0, 0))
for n, q in enumerate(plantas):
    folha_p.paste(q, (n * 32, 0))
tudo = {"alcapao": alcapao(), "escada": escada(), "tanque": tanque(), "mesa_embalar": mesa(), "estante_bunker": estante(), "bau_sementes": bau_sementes(), "bau_bunker": bau_bunker(), "caixa_provas": caixa_provas(), "lavadora": lavadora(), "quadro_de_luz": quadro_de_luz(), "plantas": folha_p}
for nome, im in tudo.items():
    im.save(pasta / f"{nome}.png")
print(len(tudo), "desenhos do bunker")

if len(sys.argv) > 2:
    ver = Image.new("RGB", (520, 130), "#6a6070")
    x = 2
    for nome in ("alcapao", "escada", "tanque", "mesa_embalar", "estante_bunker", "bau_sementes", "lavadora"):
        ver.paste(tudo[nome], (x, 4), tudo[nome])
        x += tudo[nome].width + 4
    for n in range(len(plantas)):
        if n > 2:
            ver.paste(plantas[2 if n % 2 else 1], (n * 32 + 2, 76), plantas[2 if n % 2 else 1])
        ver.paste(plantas[n], (n * 32 + 2, 76), plantas[n])
    ver.resize((ver.width * 2, ver.height * 2), Image.NEAREST).save(sys.argv[2])
