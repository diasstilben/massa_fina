"""O que fica no bunker e o alcapao que leva ate ele. Uso: python arte_bunker.py <pasta_arte> [copia ampliada]

plantas.png tem 7 quadros de 32x48: lugar sem canteiro, terra seca, terra molhada e
as quatro idades da planta (que vao por cima da terra)."""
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


def folha(d, x, y, lado, tam):
    d.polygon([(x, y), (x + lado * tam, y - tam // 2 - 1), (x + lado * (tam - 1), y + 1)], fill="#3cae97")
    d.line((x, y, x + lado * (tam - 1), y - tam // 2), fill="#8df0d6")


def planta(idade):
    im, d = novo(32, 48)
    base = 32
    altura = (5, 12, 20, 27)[idade]
    d.line((16, base, 16, base - altura), fill="#2a7d6d", width=2)
    y, k = base - 3, 0
    while y > base - altura:
        tam = max(3, min(4 + idade * 3, (y - (base - altura)) // 2 + 3))
        folha(d, 16, y, -1, tam)
        folha(d, 17, y - 1, 1, tam)
        y -= 5
        k += 1
    folha(d, 16, base - altura + 1, -1, 3 + idade)
    folha(d, 17, base - altura + 1, 1, 3 + idade)
    if idade == 3:  # botoes rosa: esta no ponto
        for x, y in ((14, 3), (18, 6), (9, 13), (22, 14), (12, 20), (20, 21)):
            d.ellipse((x, y, x + 3, y + 3), fill="#ef7fc0")
            d.point((x + 1, y + 1), fill="#ffd0ea")
    return contornar(im)


plantas = [lugar(), terra("#6e4d36", "#8f6a4c", "#543824"), terra("#3f2a20", "#5b4030", "#2a1b15")] + [planta(i) for i in range(4)]
folha_p = Image.new("RGBA", (32 * len(plantas), 48), (0, 0, 0, 0))
for n, q in enumerate(plantas):
    folha_p.paste(q, (n * 32, 0))
tudo = {"alcapao": alcapao(), "escada": escada(), "tanque": tanque(), "mesa_embalar": mesa(), "estante_bunker": estante(), "plantas": folha_p}
for nome, im in tudo.items():
    im.save(pasta / f"{nome}.png")
print(len(tudo), "desenhos do bunker")

if len(sys.argv) > 2:
    ver = Image.new("RGB", (230, 130), "#6a6070")
    x = 2
    for nome in ("alcapao", "escada", "tanque", "mesa_embalar", "estante_bunker"):
        ver.paste(tudo[nome], (x, 4), tudo[nome])
        x += tudo[nome].width + 4
    for n in range(7):
        if n > 2:
            ver.paste(plantas[2 if n % 2 else 1], (n * 32 + 2, 76), plantas[2 if n % 2 else 1])
        ver.paste(plantas[n], (n * 32 + 2, 76), plantas[n])
    ver.resize((ver.width * 4, ver.height * 4), Image.NEAREST).save(sys.argv[2])
