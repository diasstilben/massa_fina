# Executado dentro de arte.py, antes de montar o atlas: usa as funcoes de la.
import numpy as np

rng = np.random.default_rng(5)


def onda(n):
    """Ruido suave que emenda sem costura entre quadros vizinhos, de -1 a 1."""
    g = rng.random((n, n)).astype("float32")
    g = np.tile(g, (3, 3))
    im = Image.fromarray((g * 255).astype("uint8")).resize((T * 3, T * 3), Image.BICUBIC)
    return np.asarray(im)[T:2 * T, T:2 * T].astype("float32") / 127.5 - 1


def textura(im, suave, fino):
    a = np.asarray(im.convert("RGBA")).astype("float32")
    n = onda(4) * suave + onda(8) * suave * .6 + (rng.random((T, T)) * 2 - 1) * fino
    escuro = a[..., :3].sum(-1) < 130  # preserva os contornos
    a[..., :3] *= (1 + np.where(escuro, 0, n))[..., None]
    return Image.fromarray(np.clip(a, 0, 255).astype("uint8"), "RGBA")


FORCA = {"salao": (.05, .035), "cozinha": (.07, .04), "fundos": (.10, .05), "grama": (.09, .05), "calcada": (.07, .045),
         "meio_fio": (.07, .05), "rua": (.08, .06), "asfalto": (.08, .06), "telhado": (.07, .05), "topo": (.06, .04),
         "frente": (.07, .05), "casa": (.06, .035)}

for v in range(3, 6):
    guardar(f"grama{v}", grama(v if v == 5 else 0))
for v in (2, 3):
    guardar(f"calcada{v}", calcada(0))
for v in range(4):
    guardar(f"asfalto{v}", rua(""))


def terra_(v):
    im, d = novo(cor=rgba("#7d6743"))
    ruido(im, "#6b5736", 150, 170)
    ruido(im, "#91794f", 110, 170)
    for _ in range(3 + v * 2):
        x, y = random.randint(2, 27), random.randint(2, 28)
        d.rectangle((x, y, x + 2, y + 1), fill="#a39274")
        d.line((x, y + 2, x + 2, y + 2), fill="#574628")
    return textura(im, .10, .05)


for v in range(3):
    guardar(f"terra{v}", terra_(v))


def madeira(v):
    im, d = novo(cor=rgba("#8d5f38"))
    for i, y in enumerate(range(0, 32, 8)):
        d.rectangle((0, y, 31, y + 7), fill=("#91633b", "#8a5c36", "#966840", "#865833")[(i + v) % 4])
        d.line((0, y, 31, y), fill="#a97a4d")
        d.line((0, y + 7, 31, y + 7), fill="#5c3b22")
        x = (5, 21, 13, 28)[(i + v) % 4]
        d.line((x, y, x, y + 7), fill="#5c3b22")
        d.point([(x - 2, y + 2), (x + 2, y + 5)], fill="#4a2f1b")
        for _ in range(3):
            a = random.randint(0, 22)
            b = y + random.randint(2, 5)
            d.line((a, b, a + random.randint(4, 9), b), fill="#7b5130")
    if v == 2:
        d.ellipse((17, 10, 21, 13), outline="#5c3b22")
    return textura(im, .05, .035)


def azulejo(v):
    im, d = novo(cor=rgba("#a9bfc0"))
    for x in range(0, 32, 8):
        for y in range(0, 32, 8):
            d.rectangle((x, y, x + 6, y + 6), fill="#c4d6d4" if (x + y) % 16 else "#9cbcc0")
            d.line((x, y, x + 6, y), fill="#dce8e5")
    if v == 1:
        mancha(im, "#5c6a5a", 26, 18, 20, 9, 6)
    return textura(im, .04, .025)


def piso_dp(v):
    im, d = novo(cor=rgba("#77808a"))
    d.rectangle((0, 0, 30, 30), fill="#808994")
    d.line((0, 0, 30, 0), fill="#98a1ab")
    d.line((0, 0, 0, 30), fill="#98a1ab")
    d.line((31, 0, 31, 31), fill="#5d656e")
    d.line((0, 31, 31, 31), fill="#5d656e")
    ruido(im, "#6c7580", 40, 130)
    if v == 1:
        mancha(im, "#3c424a", 24, 15, 17, 11, 7)
    elif v == 2:
        d.line((4, 22, 12, 19, 18, 24), fill="#69717b")
    return textura(im, .05, .03)


for v in range(3):
    guardar(f"madeira{v}", madeira(v))
    guardar(f"dp{v}", piso_dp(v))
for v in range(2):
    guardar(f"azulejo{v}", azulejo(v))

# ---------- ruas em pe, meio-fio dos outros lados e faixas ----------
mf = rua("meio_fio")
guardar("meio_fio_b", mf.transpose(Image.FLIP_TOP_BOTTOM))
guardar("meio_fio_e", mf.transpose(Image.ROTATE_90))
guardar("meio_fio_d", mf.transpose(Image.ROTATE_270))
guardar("rua_v", rua("linha").transpose(Image.ROTATE_90))
im = rua("")
d = ImageDraw.Draw(im)
for y in (2, 18):
    d.rectangle((0, y, 31, y + 8), fill="#c9c5b8")
ruido(im, "#6d6a6c", 90, 170)
guardar("faixa_h", im)
guardar("faixa_v", im.transpose(Image.ROTATE_90))

for n, (nome, im, solido) in enumerate(quadros):
    for prefixo, (s_, f_) in FORCA.items():
        if nome.startswith(prefixo):
            quadros[n] = (nome, textura(im, s_, f_), solido)
            break

# ---------- franja de grama invadindo calcada e terra (bits: 1 cima 2 baixo 4 esquerda 8 direita) ----------
VERDES = ("#3b5f28", "#47702f", "#578439", "#6b9a45")
for m in range(1, 16):
    im, d = novo()
    for bit in (1, 2, 4, 8):
        if m & bit:
            for i in range(0, 32):
                n = random.randint(1, 6)
                c = random.choice(VERDES)
                d.line({1: (i, 0, i, n), 2: (i, 31, i, 31 - n), 4: (0, i, n, i), 8: (31, i, 31 - n, i)}[bit], fill=c)
    guardar(f"franja{m}", im)

# ---------- marcas soltas no chao ----------
im, d = novo()
for _ in range(9):
    x, y = random.randint(3, 27), random.randint(3, 27)
    d.line((x, y, x + 2, y + 1), fill=random.choice(("#a8772f", "#8d5a26", "#6f7a33", "#b98d3b")))
guardar("m_folhas", im)
im, d = novo()
d.polygon([(8, 12), (18, 9), (21, 18), (11, 21)], fill="#d9d5c8", outline="#8f8b80")
d.line((11, 14, 17, 12), fill="#8f8b80")
d.line((12, 17, 18, 15), fill="#8f8b80")
guardar("m_papel", im)
im, d = novo()
d.line((3, 6, 9, 10, 12, 17, 20, 19, 26, 28), fill=(40, 34, 34, 190))
d.line((12, 17, 8, 25), fill=(40, 34, 34, 160))
d.line((20, 19, 27, 15), fill=(40, 34, 34, 150))
guardar("m_rachadura", im)
im, d = novo()
d.ellipse((4, 9, 27, 24), fill=(52, 66, 78, 150))
d.ellipse((8, 11, 20, 18), fill=(120, 148, 162, 110))
d.line((10, 13, 15, 12), fill=(210, 228, 232, 170))
guardar("m_poca", im)
im, d = novo()
d.ellipse((6, 8, 24, 23), fill=(22, 18, 22, 110))
d.ellipse((18, 19, 27, 26), fill=(22, 18, 22, 80))
guardar("m_oleo", im)
im, d = novo()
d.ellipse((4, 4, 27, 27), fill="#3a383c", outline="#201e22")
d.ellipse((6, 6, 25, 25), outline="#625f64")
for y in range(9, 24, 4):
    d.line((9, y, 22, y), fill="#201e22")
    d.line((9, y + 1, 22, y + 1), fill="#57545a")
guardar("m_bueiro", im)
im, d = novo()
for _ in range(16):
    x, y = random.randint(5, 26), random.randint(9, 27)
    d.line((x, y, x + random.randint(-2, 2), y - random.randint(4, 8)), fill=random.choice(VERDES[1:] + ("#7fae54",)))
guardar("m_tufo", im)
im, d = novo()
for _ in range(7):
    x, y = random.randint(4, 27), random.randint(5, 26)
    d.line((x, y, x, y + 4), fill="#325222")
    c = random.choice(("#e2c04a", "#d97a9b", "#e9e2c4", "#c9574a"))
    d.point([(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)], fill=c)
    d.point((x, y), fill="#fff3c0")
guardar("m_flores", im)
im, d = novo()
for x, y, r in ((9, 12, 4), (19, 18, 5), (22, 9, 3)):
    d.ellipse((x - r, y - r + 1, x + r, y + r), fill="#77736b", outline="#403c38")
    d.line((x - r + 2, y - r + 3, x, y - r + 2), fill="#a39f95")
guardar("m_pedras", im)

# tapete 3x2 e capacho 2x1
im, d = novo(96, 64)
d.rounded_rectangle((3, 5, 92, 58), 3, fill="#7d2f33")
d.rounded_rectangle((7, 9, 88, 54), 2, outline="#d1a75a")
d.rounded_rectangle((11, 13, 84, 50), 2, fill="#8f3a3c", outline="#5b2126")
for x in range(20, 80, 14):
    d.polygon([(x, 31), (x + 5, 24), (x + 10, 31), (x + 5, 38)], fill="#d1a75a", outline="#5b2126")
for x in range(4, 92, 3):
    d.point([(x, 4), (x, 59)], fill="#d9c9a0")
ruido(im, "#5b2126", 160, 70, (5, 7, 90, 56))
guardar("tapete", im)


# ---------- moveis ----------
def movel(nome, w, h, desenho, solido=True, cor=ESCURO):
    im, d = novo(w * T, h * T)
    desenho(im, d)
    guardar(nome, contornar(im, cor), solido)


def cama(im, d):
    d.rounded_rectangle((3, 3, 28, 60), 2, fill="#6a4229")
    d.rectangle((4, 3, 27, 8), fill="#8a5c34")
    d.line((4, 4, 27, 4), fill="#b98650")
    d.rectangle((5, 9, 26, 56), fill="#d9d2be")
    d.rounded_rectangle((7, 11, 24, 21), 3, fill="#f2eddd", outline="#b0a78f")
    d.rectangle((5, 25, 26, 56), fill="#3f6f7a")
    d.rectangle((5, 25, 26, 29), fill="#7ab0ba")
    for x, y in ((9, 34), (17, 41), (11, 48)):
        d.line((x, y, x + 7, y + 3), fill="#2f5660")
        d.line((x, y - 1, x + 7, y + 2), fill="#5b929d")


def beliche(im, d):
    d.rectangle((3, 4, 28, 60), fill="#6a6f72")
    d.line((4, 5, 27, 5), fill="#a3a9ab")
    d.rectangle((6, 8, 25, 56), fill="#a39a86")
    d.rounded_rectangle((8, 10, 23, 19), 2, fill="#cfc8b4", outline="#857c69")
    d.rectangle((6, 24, 25, 56), fill="#6d6a56")
    d.line((6, 24, 25, 24), fill="#8f8b72")
    d.line((9, 36, 20, 40), fill="#55523f")
    d.line((10, 47, 22, 45), fill="#55523f")


def privada(im, d):
    d.rectangle((9, 3, 22, 11), fill="#d5dcda")
    d.line((10, 4, 21, 4), fill="#f4f8f6")
    d.rectangle((14, 5, 17, 6), fill="#8c9694")
    d.ellipse((8, 10, 23, 27), fill="#dfe6e4")
    d.ellipse((11, 13, 20, 24), fill="#8fb0ba", outline="#a5b0ae")
    d.line((13, 16, 16, 15), fill="#cfe4e8")


def pia_b(im, d):
    d.rounded_rectangle((4, 7, 27, 24), 4, fill="#dfe6e4")
    d.ellipse((8, 11, 23, 21), fill="#a9b8b8", outline="#8c9694")
    d.rectangle((14, 6, 17, 12), fill="#8f9694")
    d.rectangle((5, 25, 26, 28), fill="#a5b0ae")


def chuveiro(im, d):
    d.rectangle((2, 2, 29, 29), fill="#b9cccc")
    d.rectangle((5, 5, 26, 26), fill="#cfdfdd", outline="#8fa5a6")
    d.ellipse((13, 13, 18, 18), fill="#5b6769")
    for x, y in ((8, 9), (21, 8), (9, 21), (22, 22)):
        d.line((x, y, x + 1, y + 2), fill="#8fc0cf")
    d.rectangle((3, 3, 9, 6), fill="#8e9497")


def guarda_roupa(im, d):
    d.rectangle((2, 12, 29, 61), fill="#7c5033")
    d.rectangle((2, 12, 29, 18), fill="#a3713f")
    d.line((3, 13, 28, 13), fill="#c79558")
    for x in (4, 17):
        d.rectangle((x, 21, x + 11, 57), fill="#8a5c34", outline="#50311f")
        d.line((x + 2, 24, x + 2, 54), fill="#a3713f")
    d.rectangle((13, 38, 14, 42), fill="#d8b34c")
    d.rectangle((18, 38, 19, 42), fill="#d8b34c")


def estante(im, d):
    d.rectangle((2, 10, 29, 61), fill="#6a4229")
    d.line((3, 11, 28, 11), fill="#a3713f")
    for y in (14, 30, 46):
        d.rectangle((4, y, 27, y + 12), fill="#33211a")
        x = 5
        while x < 25:
            w = random.randint(2, 3)
            t = random.randint(1, 4)
            c = random.choice(("#a83a32", "#4d7f49", "#c9b18a", "#3f6f7a", "#d1a75a", "#6d4c78"))
            d.rectangle((x, y + t, x + w - 1, y + 12), fill=c)
            x += w + (random.random() < .25)
        d.line((4, y + 13, 27, y + 13), fill="#8a5c34")


def mesa_pc(im, d):
    d.rectangle((1, 6, 62, 22), fill="#a3713f")
    d.line((1, 7, 62, 7), fill="#c79558")
    for y in (12, 17):
        d.line((2, y, 61, y), fill="#946335")
    d.rectangle((1, 23, 62, 29), fill="#6a4229")
    d.rectangle((44, 23, 60, 28), fill="#7c5033", outline="#50311f")
    d.rectangle((18, 1, 41, 15), fill="#2a2d33")
    d.rectangle((20, 3, 39, 12), fill="#4f8ea3")
    d.line((22, 5, 32, 5), fill="#bfe6ee")
    d.line((22, 8, 36, 8), fill="#8fc6d4")
    d.rectangle((20, 17, 38, 20), fill="#d3d0c5", outline="#8f8b80")
    d.rectangle((6, 10, 13, 19), fill="#ece7d8", outline="#8f8b80")
    d.line((8, 13, 11, 13), fill="#8f8b80")
    d.rectangle((49, 9, 54, 15), fill="#a83a32")
    d.line((50, 9, 53, 9), fill="#3a2016")


def mesa_chefe(im, d):
    d.rectangle((1, 5, 62, 21), fill="#6d3f28")
    d.line((1, 6, 62, 6), fill="#9a6040")
    d.rectangle((1, 22, 62, 30), fill="#4a2a1b")
    for x in (3, 23, 43):
        d.rectangle((x, 24, x + 17, 28), fill="#5a3422", outline="#331c12")
    d.rectangle((22, 8, 41, 18), fill="#2f5a3c")
    d.rectangle((25, 9, 36, 17), fill="#ece7d8", outline="#8f8b80")
    d.line((27, 12, 34, 12), fill="#8f8b80")
    d.rectangle((47, 7, 58, 14), fill="#26262b")
    d.line((48, 8, 57, 8), fill="#57575f")
    d.ellipse((7, 8, 14, 15), fill="#d8b34c", outline="#7d6322")


def fogao(im, d):
    d.rectangle((2, 3, 29, 18), fill="#c5cac8")
    for x, y in ((5, 5), (18, 5), (5, 11), (18, 11)):
        d.ellipse((x, y, x + 8, y + 5), fill="#33363a", outline="#17191b")
    d.rectangle((2, 19, 29, 29), fill="#9aa19f")
    d.rectangle((6, 22, 25, 28), fill="#2c3034")
    d.line((7, 23, 12, 27), fill="#5a6268")
    d.line((5, 20, 26, 20), fill="#dfe4e2")


def pia_coz(im, d):
    d.rectangle((0, 3, 31, 18), fill="#b9b3a6")
    d.line((0, 4, 31, 4), fill="#dcd7ca")
    d.rectangle((6, 7, 25, 16), fill="#7d8685", outline="#555d5c")
    d.rectangle((9, 9, 22, 14), fill="#98a3a2")
    d.rectangle((14, 3, 17, 9), fill="#d5dbd9")
    d.rectangle((0, 19, 31, 29), fill="#7c5033")
    d.line((15, 20, 15, 28), fill="#50311f")
    d.point([(13, 23), (18, 23)], fill="#d8b34c")


def tv(im, d):
    d.rectangle((2, 17, 61, 29), fill="#6a4229")
    d.line((2, 17, 61, 17), fill="#a3713f")
    for x in (5, 25, 45):
        d.rectangle((x, 20, x + 14, 27), fill="#4a2c1c")
    d.rectangle((13, 0, 50, 18), fill="#1d1f24")
    d.rectangle((15, 2, 48, 15), fill="#33596b")
    d.polygon([(19, 15), (32, 2), (39, 2), (26, 15)], fill="#4c7c90")
    d.rectangle((54, 11, 59, 16), fill="#4d7f49")


def sofa(im, d):
    d.rounded_rectangle((2, 4, 61, 28), 5, fill="#8a4a35")
    d.rounded_rectangle((8, 3, 31, 15), 3, fill="#b3694c")
    d.rounded_rectangle((32, 3, 55, 15), 3, fill="#b3694c")
    d.line((10, 5, 28, 5), fill="#d08a69")
    d.line((35, 5, 53, 5), fill="#d08a69")
    d.rounded_rectangle((4, 16, 59, 27), 4, fill="#9c553d")
    d.line((7, 17, 56, 17), fill="#c07a5b")


def arquivo(im, d):
    d.rectangle((3, 16, 28, 61), fill="#7d8685")
    d.rectangle((3, 16, 28, 22), fill="#a5afae")
    d.line((4, 17, 27, 17), fill="#cdd5d3")
    for y in (25, 37, 49):
        d.rectangle((5, y, 26, y + 10), fill="#8c9695", outline="#566060")
        d.rectangle((12, y + 5, 19, y + 6), fill="#3e4645")
        d.rectangle((13, y + 2, 18, y + 3), fill="#ece7d8")


def bebedouro(im, d):
    d.rounded_rectangle((9, 14, 22, 34), 4, fill="#7fb6cc")
    d.line((11, 18, 11, 31), fill="#c5e6f0")
    d.rectangle((7, 35, 24, 60), fill="#d5dbd9")
    d.rectangle((9, 40, 22, 47), fill="#8c9695")
    d.point([(12, 42), (13, 42)], fill="#3f6fa8")
    d.point([(18, 42), (19, 42)], fill="#b3443a")


def bandeira(im, d):
    d.rectangle((9, 8, 10, 58), fill="#c9a65a")
    d.ellipse((8, 5, 11, 8), fill="#e8cf86")
    d.rectangle((5, 57, 15, 60), fill="#6a4229")
    d.polygon([(11, 11), (29, 13), (28, 34), (11, 32)], fill="#2f8a4a")
    d.polygon([(13, 22), (20, 15), (27, 23), (20, 30)], fill="#e8c53a")
    d.ellipse((17, 19, 23, 26), fill="#2d4c8f")


def cad_esc(im, d):
    d.rounded_rectangle((8, 5, 23, 18), 4, fill="#33363d")
    d.line((10, 6, 21, 6), fill="#5c616b")
    d.rounded_rectangle((7, 15, 24, 23), 3, fill="#3f434c")
    d.rectangle((15, 24, 16, 27), fill="#8e9497")
    d.line((9, 28, 22, 28), fill="#1f2125")


def grade(im, d):
    for x in range(2, 32, 6):
        d.rectangle((x, 2, x + 2, 29), fill="#7a8184")
        d.line((x, 2, x, 29), fill="#b0b7b9")
    for y in (4, 25):
        d.rectangle((0, y, 31, y + 2), fill="#5d6467")
        d.line((0, y, 31, y), fill="#9aa1a3")


def banco(im, d):
    for y in (6, 11, 17, 21):
        d.rectangle((3, y, 60, y + 3), fill="#9a6838")
        d.line((3, y, 60, y), fill="#c08c55")
    for x in (7, 52):
        d.rectangle((x, 5, x + 3, 28), fill="#3b4246")
        d.line((x, 5, x, 28), fill="#666f73")


for nome, w, h, f in (("cama", 1, 2, cama), ("beliche", 1, 2, beliche), ("privada", 1, 1, privada), ("pia_b", 1, 1, pia_b),
                      ("chuveiro", 1, 1, chuveiro), ("guarda_roupa", 1, 2, guarda_roupa), ("estante", 1, 2, estante),
                      ("mesa_pc", 2, 1, mesa_pc), ("mesa_chefe", 2, 1, mesa_chefe), ("fogao", 1, 1, fogao), ("pia_coz", 1, 1, pia_coz),
                      ("tv", 2, 1, tv), ("sofa", 2, 1, sofa), ("arquivo", 1, 2, arquivo), ("bebedouro", 1, 2, bebedouro),
                      ("bandeira", 1, 2, bandeira), ("cad_esc", 1, 1, cad_esc), ("grade", 1, 1, grade), ("banco", 2, 1, banco)):
    movel(nome, w, h, f)

# ---------- praca e rua ----------
im, d = novo(96, 96)
d.ellipse((3, 10, 92, 92), fill=(12, 8, 10, 90))
d.ellipse((4, 6, 91, 86), fill="#8f8a7e", outline=ESCURO)
d.ellipse((6, 7, 89, 80), fill="#b5afa1")
d.ellipse((14, 14, 81, 72), fill="#4a4640")
d.ellipse((15, 17, 80, 72), fill="#3f7f96")
d.ellipse((22, 23, 73, 66), fill="#5a9db3")
for x, y, r in ((30, 32, 6), (62, 36, 7), (34, 56, 7), (60, 58, 5)):
    d.arc((x - r, y - r // 2, x + r, y + r // 2), 0, 300, fill="#b5dde6")
d.ellipse((37, 40, 58, 54), fill="#8f8a7e", outline=ESCURO)
d.rectangle((44, 22, 51, 47), fill="#a39d90", outline=ESCURO)
d.ellipse((34, 14, 61, 28), fill="#b5afa1", outline=ESCURO)
d.ellipse((38, 16, 57, 25), fill="#7fc0d2")
for x in (38, 47, 56):
    d.line((x, 24, x + (x - 47) // 3, 44), fill="#d5f0f5")
for a in range(0, 90, 11):
    d.line((6 + a, 78 - abs(a - 42) // 4 + 6, 6 + a, 82 - abs(a - 42) // 4 + 6), fill="#77736b")
guardar("fonte", im, True)

im, d = novo(32, 96)
d.rectangle((14, 22, 17, 90), fill="#3f464a")
d.line((14, 22, 14, 90), fill="#707a7e")
d.rectangle((11, 86, 20, 92), fill="#33393c")
d.polygon([(8, 18), (23, 18), (20, 6), (11, 6)], fill="#ffe9a8")
d.polygon([(10, 17), (15, 17), (15, 7), (12, 7)], fill="#fff8dc")
d.rectangle((7, 18, 24, 20), fill="#33393c")
d.rectangle((9, 4, 22, 6), fill="#33393c")
guardar("poste", contornar(im), True)

im, d = novo(32, 64)
d.rectangle((14, 28, 17, 58), fill="#5a6165")
d.rectangle((10, 57, 21, 60), fill="#3f464a")
d.pieslice((1, 5, 30, 44), 180, 360, fill="#2f6f9f")
d.rectangle((1, 24, 30, 31), fill="#2f6f9f")
d.pieslice((4, 11, 27, 44), 180, 360, fill="#1d2c38")
d.rectangle((4, 27, 27, 31), fill="#1d2c38")
d.arc((3, 7, 28, 40), 195, 290, fill="#7fb8dc", width=2)
d.rectangle((11, 20, 20, 33), fill="#8e9497", outline="#3b4043")
d.rectangle((13, 22, 18, 24), fill="#33464f")
guardar("orelhao", contornar(im), True)

# viatura: carro branco com faixa azul e giroflex, sem marca de policia real
im = carro("#d9d9d2", "#f6f6f0", "#a3a49e")
d = ImageDraw.Draw(im)
d.rectangle((9, 38, 86, 42), fill="#2d5a9a")
d.line((9, 37, 86, 37), fill="#d8b34c")
d.rectangle((40, 7, 48, 10), fill="#d2453a", outline=ESCURO)
d.rectangle((49, 7, 57, 10), fill="#3f7fd0", outline=ESCURO)
guardar("viatura", im, True)
guardar("carro_c", carro("#8f3f38", "#c0685c", "#662a26"), True)

for letra, cores in (("c", ("#b59a62", "#c9b07a", "#8a7446")), ("d", ("#a8756c", "#bd8c82", "#7f554e"))):
    for tipo in ("lisa", "janela", "porta", "loja"):
        guardar(f"casa_{letra}_{tipo}", textura(casa(tipo, *cores), .06, .035), True)

# ---------- letreiros ----------
FONTE = {"A": "010 101 111 101 101", "C": "011 100 100 100 011", "D": "110 101 101 101 110", "E": "111 100 110 100 111",
         "F": "111 100 110 100 100", "G": "011 100 101 101 011", "I": "1 1 1 1 1", "L": "100 100 100 100 111",
         "M": "10001 11011 10101 10001 10001", "N": "1001 1101 1011 1001 1001", "S": "011 100 010 001 110", " ": "00 00 00 00 00"}


def letreiro(nome, texto, fundo, borda, cor):
    largura = sum(len(FONTE[c].split()[0]) * 2 + 2 for c in texto) - 2
    assert largura <= 88, (texto, largura)
    im, d = novo(96, 32)
    x = (96 - largura) // 2
    d.rounded_rectangle((x - 5, 4, x + largura + 4, 23), 2, fill=fundo, outline=borda)
    for c in texto:
        linhas_ = FONTE[c].split()
        for j, l in enumerate(linhas_):
            for i, b in enumerate(l):
                if b == "1":
                    d.rectangle((x + i * 2, 9 + j * 2, x + i * 2 + 1, 10 + j * 2), fill=cor)
        x += len(linhas_[0]) * 2 + 2
    guardar(nome, contornar(im))


letreiro("placa_mf", "MASSA FINA", "#2f5b35", "#d8b34c", "#f2eddd")
letreiro("placa_dp", "DELEGACIA", "#274a7d", "#c9ccca", "#f2f4f6")


# ---------- portas novas: quadro 0 fechada, quadro 1 aberta ----------
def folha_porta(nome, fechada, aberta):
    im = Image.new("RGBA", (fechada.width, 64), (0, 0, 0, 0))
    im.paste(fechada, (0, 0))
    im.paste(aberta, (0, 32))
    im.save(saida / nome)


fechada, d = novo(64, 32)
for i in range(2):
    q = next(im for n, im, _ in quadros if n == f"entrada_{i}_0")
    fechada.paste(q, (i * 32, 0))
aberta, d = novo(64, 32)
for x in (0, 57):
    d.rectangle((x, 0, x + 6, 31), fill="#3f5a45", outline=ESCURO)
    d.rectangle((x + 2, 3, x + 4, 28), fill="#9accd2")
folha_porta("porta_dupla.png", fechada, aberta)

fechada, d = novo()
d.rectangle((0, 0, 31, 31), fill="#4a2c1c")
d.rectangle((3, 1, 28, 31), fill="#8a5c34")
for y in (4, 18):
    d.rectangle((6, y, 14, y + 10), fill="#7c5033", outline="#50311f")
    d.rectangle((17, y, 25, y + 10), fill="#7c5033", outline="#50311f")
d.rectangle((25, 15, 26, 18), fill="#d8b34c")
d.line((0, 31, 31, 31), fill=ESCURO)
aberta, d = novo()
d.rectangle((0, 0, 2, 31), fill="#4a2c1c")
d.rectangle((3, 0, 7, 31), fill="#8a5c34", outline=ESCURO)
d.rectangle((29, 0, 31, 31), fill="#4a2c1c")
folha_porta("porta_simples.png", fechada, aberta)

base = next(im for n, im, _ in quadros if n == "grade")
fechada = base.copy()
d = ImageDraw.Draw(fechada)
d.rectangle((21, 12, 27, 18), fill="#4a4e51", outline=ESCURO)
d.rectangle((23, 14, 24, 16), fill="#d8b34c")
aberta, d = novo()
d.rectangle((0, 1, 4, 30), fill="#7a8184", outline=ESCURO)
d.line((2, 3, 2, 28), fill="#b0b7b9")
folha_porta("porta_grade.png", fechada, aberta)


# ---------- telhados e mural ----------
im, d = novo(64, 64)
d.ellipse((6, 34, 60, 60), fill=(18, 11, 14, 100))
d.rectangle((9, 20, 52, 48), fill="#2f6f9f")
d.pieslice((9, 36, 52, 57), 0, 180, fill="#2f6f9f")
d.rectangle((38, 20, 52, 48), fill="#245679")
d.pieslice((30, 36, 52, 57), 0, 90, fill="#245679")
for y in (28, 38):
    d.arc((9, y - 6, 52, y + 8), 0, 180, fill="#245679")
d.line((14, 24, 14, 48), fill="#5f9fcb", width=2)
d.ellipse((6, 8, 55, 30), fill="#3f86b8", outline=ESCURO)
d.ellipse((12, 11, 49, 25), fill="#5f9fcb")
d.ellipse((25, 14, 36, 21), fill="#3f86b8", outline="#245679")
guardar("caixa_dagua", contornar(im))
im, d = novo()
d.ellipse((8, 20, 27, 29), fill=(18, 11, 14, 90))
d.line((16, 14, 16, 26), fill="#5a6165", width=2)
d.ellipse((5, 3, 24, 19), fill="#c5cac8")
d.ellipse((8, 5, 22, 16), fill="#9aa19f")
d.line((14, 11, 22, 4), fill="#3f464a")
d.ellipse((21, 2, 24, 5), fill="#b3443a")
guardar("antena", contornar(im))
im, d = novo()
d.rectangle((4, 6, 27, 26), fill="#8e9497")
d.rectangle((6, 8, 25, 24), fill="#5f8f9e")
d.polygon([(9, 24), (18, 8), (22, 8), (13, 24)], fill="#93c2cc")
d.line((15, 8, 15, 24), fill="#8e9497")
d.line((4, 27, 27, 27), fill="#4a2a20")
guardar("claraboia", contornar(im))
im, d = novo()
d.rectangle((3, 4, 28, 25), fill="#7b5030")
d.rectangle((5, 6, 26, 23), fill="#b58a58")
for x, y, w, h, c in ((7, 8, 6, 7, "#ece7d8"), (15, 7, 5, 6, "#e8d25a"), (21, 9, 5, 7, "#ece7d8"), (9, 17, 7, 5, "#a9c6d4"), (18, 17, 6, 5, "#ece7d8")):
    d.rectangle((x, y, x + w - 1, y + h - 1), fill=c)
    d.line((x + 1, y + 3, x + w - 3, y + 3), fill="#7d786c")
    d.point((x + w // 2, y), fill="#b3443a")
guardar("mural", contornar(im))

def bau(im, d):
    d.ellipse((2, 24, 30, 31), fill=(18, 11, 14, 100))
    d.rectangle((2, 13, 29, 28), fill="#8a5a34")
    d.rounded_rectangle((2, 4, 29, 15), 4, fill="#a8703f")
    d.line((5, 5, 26, 5), fill="#cf9a62")
    for y in (18, 23):
        d.line((3, y, 28, y), fill="#6b4329")
    for x in (5, 23):
        d.rectangle((x, 4, x + 3, 28), fill="#5a6068")
        d.line((x, 4, x, 28), fill="#8b949e")
    d.line((2, 15, 29, 15), fill="#4a2c1a")
    d.rectangle((13, 13, 18, 19), fill="#d9a62e")
    d.rectangle((15, 15, 16, 17), fill="#4a2c1a")


movel("bau", 1, 1, bau)