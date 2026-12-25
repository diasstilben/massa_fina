"""Cria todos os sons do jogo, sem gravacao nenhuma: notas, ruidos e ritmos feitos por conta.
Uso: python som.py <pasta_audio> <pasta_temporaria>

Os efeitos vao direto para a pasta de audio, em wav. As musicas e os sons que se repetem
vao para a pasta temporaria, e guardar_musicas.gd os comprime e poe na pasta de audio."""
import re
import sys
import wave
from pathlib import Path

import numpy as np

SR = 32000
acaso = np.random.default_rng(21)
NOTAS = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


# --- basico ---

def hz(nome):
    letra, acidente, oitava = re.fullmatch(r"([A-G])([#b]?)(\d)", nome).groups()
    midi = 12 * (int(oitava) + 1) + NOTAS[letra] + {"#": 1, "b": -1, "": 0}[acidente]
    return midi_hz(midi)


def midi_hz(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def tempo(dur):
    return np.arange(int(SR * dur)) / SR


def seno(f, t, fase=0.0):
    return np.sin(2 * np.pi * f * t + fase)


def ruido(n):
    return acaso.uniform(-1, 1, n)


def filtrar(x, de=0.0, ate=1e9, volta=False):
    """Deixa so uma faixa de frequencias. As bordas sao suaves."""
    n = len(x) if volta else len(x) * 2
    f = np.fft.rfftfreq(n, 1 / SR)
    forma = 1 / (1 + (f / ate) ** 6)
    if de > 0:
        forma *= 1 - 1 / (1 + (f / de) ** 6)
    return np.fft.irfft(np.fft.rfft(x, n) * forma, n)[:len(x)]


def bordas(x, entra=0.003, sai=0.01):
    x = x.copy()
    a, b = max(int(SR * entra), 1), max(int(SR * sai), 1)
    x[:a] *= np.linspace(0, 1, a)[:len(x[:a])]
    x[-b:] *= np.linspace(1, 0, b)[-len(x[-b:]):]
    return x


def varredura(f0, f1, dur, curva=1.0):
    """Tom que desliza de f0 a f1."""
    t = tempo(dur)
    f = f0 + (f1 - f0) * (t / dur) ** curva
    return np.sin(2 * np.pi * np.cumsum(f) / SR)


def juntar(*partes):
    """Cada parte: (segundo em que comeca, som, volume)."""
    fim = max(int(SR * q) + len(s) for q, s, _ in partes)
    x = np.zeros(fim)
    for q, s, v in partes:
        i = int(SR * q)
        x[i:i + len(s)] += s * v
    return x


def gravar(caminho, x, pico=0.8):
    x = x - x.mean()
    x = x * pico / max(np.abs(x).max(), 1e-9)
    with wave.open(str(caminho), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())


# --- instrumentos ---

def violao(f, dur, brilho=1.0):
    t = tempo(dur + 0.5)
    x = sum(np.sin(np.pi * k * 0.22) / k ** 1.1 * brilho ** (k - 1) * seno(f * k * (1 + 0.0003 * k * k), t) * np.exp(-t * (1.8 + 0.9 * k))
            for k in range(1, 9) if f * k < SR / 2.2)
    solta = np.where(t > dur, np.exp(-(t - dur) * 14), 1.0)
    return bordas(x * solta, 0.002, 0.03)


def cavaquinho(f, dur):
    return violao(f, dur, 1.25) * 0.9


def baixo(f, dur):
    t = tempo(dur + 0.08)
    x = seno(f, t) + 0.45 * seno(2 * f, t) * np.exp(-t * 5) + 0.15 * seno(3 * f, t) * np.exp(-t * 9)
    return bordas(x * np.exp(-t * 1.7), 0.006, 0.07)


def flauta(f, dur):
    t = tempo(dur + 0.06)
    vibrato = 0.006 * np.clip((t - 0.18) * 4, 0, 1) * np.sin(2 * np.pi * 5.2 * t)
    fase = 2 * np.pi * np.cumsum(f * (1 + vibrato)) / SR
    x = np.sin(fase) + 0.28 * np.sin(2 * fase) + 0.09 * np.sin(3 * fase)
    x += 0.05 * filtrar(ruido(len(t)), f, f * 4)
    return bordas(x * (0.75 + 0.25 * np.exp(-t * 6)), 0.035, 0.07)


def piano(f, dur):
    """Piano eletrico."""
    t = tempo(dur + 0.4)
    x = np.sin(2 * np.pi * f * t + 1.6 * np.exp(-t * 4) * np.sin(2 * np.pi * f * t))
    x += 0.22 * np.exp(-t * 12) * seno(f * 7, t) * (f * 7 < SR / 2.2)
    solta = np.where(t > dur, np.exp(-(t - dur) * 9), 1.0)
    return bordas(x * np.exp(-t * 1.3) * solta, 0.004, 0.05)


def cordas(f, dur):
    t = tempo(dur + 0.5)
    x = sum(sum(seno(f * d * k, t, acaso.uniform(0, 6)) / k ** 1.5 for k in range(1, 6)) for d in (0.996, 1.0, 1.005))
    return bordas(x / 3, min(0.5, dur / 2), 0.5)


def surdo(forte=1.0):
    t = tempo(0.45)
    return bordas(np.sin(2 * np.pi * np.cumsum(58 + 45 * np.exp(-t * 28)) / SR) * np.exp(-t * 8), 0.002) * forte


def chocalho(forte=1.0):
    t = tempo(0.07)
    return bordas(filtrar(ruido(len(t)), 5000, 12000) * np.exp(-t * 55), 0.008) * forte


def aro(forte=1.0):
    t = tempo(0.09)
    return bordas((seno(1750, t) + 0.6 * seno(2600, t) + 0.3 * ruido(len(t))) * np.exp(-t * 75), 0.001) * forte


def tamborim(forte=1.0):
    t = tempo(0.1)
    return bordas((seno(720, t) + 0.5 * seno(1130, t) + 0.5 * filtrar(ruido(len(t)), 1500)) * np.exp(-t * 48), 0.001) * forte


def agogo(f, forte=1.0):
    t = tempo(0.4)
    return bordas((seno(f, t) + 0.5 * seno(f * 1.51, t) + 0.3 * seno(f * 2.67, t)) * np.exp(-t * 13), 0.001) * forte


def caixa_clara(forte=1.0):
    t = tempo(0.16)
    return bordas((filtrar(ruido(len(t)), 1200, 9000) + 0.6 * seno(190, t)) * np.exp(-t * 26), 0.001) * forte


# --- musicas ---

class Faixa:
    """Uma volta da musica. O que passa do fim continua no comeco, e a emenda some."""

    def __init__(self, batidas_por_minuto, compassos):
        self.batida = 60 / batidas_por_minuto
        self.x = np.zeros(round(SR * self.batida * 4 * compassos))

    def por(self, quando, som, volume):
        """quando: em batidas."""
        i = int(SR * max(quando * self.batida + acaso.normal(0, 0.003), 0))
        onde = (i + np.arange(len(som))) % len(self.x)
        self.x[onde] += som * volume * acaso.uniform(0.9, 1.05)

    def melodia(self, compasso, texto, instrumento, volume, oitava=0):
        quando = compasso * 4.0
        for nota in texto.split():
            nome, dura = nota.split(":")
            if nome != "-":
                som = instrumento(hz(nome) * 2.0 ** oitava, float(dura) * self.batida * 0.92)
                self.por(quando, som, volume)
            quando += float(dura)

    def sala(self, quanto=0.18, dura=1.1):
        """Eco de sala, que tambem da a volta."""
        t = tempo(dura)
        eco = np.zeros(len(self.x))
        eco[:len(t)] = filtrar(ruido(len(t)), 250, 4500) * np.exp(-t * 5.5 / dura)
        molhado = np.fft.irfft(np.fft.rfft(self.x) * np.fft.rfft(eco), len(self.x))
        self.x += molhado * quanto * np.abs(self.x).max() / np.abs(molhado).max()

    def fim(self):
        # Segura os picos sem estourar
        x = self.x / np.percentile(np.abs(self.x), 99.7)
        return np.tanh(x * 0.9)


TIPOS = {"maj7": (0, 4, 7, 11), "7": (0, 4, 7, 10), "m7": (0, 3, 7, 10), "m9": (0, 3, 10, 14), "6": (0, 4, 7, 9),
         "m6": (0, 3, 7, 9), "m7b5": (0, 3, 6, 10), "m": (0, 3, 7, 12), "": (0, 4, 7, 12)}


def acorde(nome):
    """Notas do acorde, na regiao do violao, e a do baixo."""
    raiz, tipo = re.fullmatch(r"([A-G][#b]?)(.*)", nome).groups()
    base = round(69 + 12 * np.log2(hz(raiz + "3") / 440))
    if base > 55:
        base -= 12
    grave = base - 12 if base >= 48 else base
    return [midi_hz(base + 12 + i) if base < 47 else midi_hz(base + i) for i in TIPOS[tipo]], midi_hz(grave), midi_hz(grave + (6 if tipo == "m7b5" else 7))


def bossa(f, compasso, nome, instrumento, volume, batida=(0, 1.5, 2.5, 3.5)):
    notas, grave, quinta = acorde(nome)
    f.por(compasso * 4, baixo(grave, 1.4 * f.batida), 0.55)
    f.por(compasso * 4 + 1.5, baixo(grave, 0.4 * f.batida), 0.3)
    f.por(compasso * 4 + 2, baixo(quinta, 1.4 * f.batida), 0.5)
    f.por(compasso * 4 + 3.5, baixo(quinta, 0.4 * f.batida), 0.28)
    for q in batida:
        for i, n in enumerate(notas):
            f.por(compasso * 4 + q + i * 0.012, instrumento(n, 0.55 * f.batida), volume)


def tema():
    """Tela inicial: sambinha animado."""
    f = Faixa(108, 32)
    acordes = "G6 E7 Am7 D7 G6 E7 Am7 D7 Cmaj7 Cm6 Bm7 E7 Am7 D7 G6 D7".split()
    canto = ["D5:.5 E5:.5 G5:1 B5:.5 A5:.5 G5:1", "G#5:1.5 B5:.5 D6:1 B5:1", "C6:.5 B5:.5 A5:1 E5:1 G5:1", "F#5:1.5 A5:.5 D5:2",
             "D5:.5 E5:.5 G5:1 B5:.5 A5:.5 B5:1", "D6:1.5 B5:.5 G#5:1 E5:1", "A5:.5 B5:.5 C6:1 A5:.5 G5:.5 E5:1", "F#5:3 -:1",
             "E5:.5 G5:.5 B5:1 A5:.5 G5:.5 E5:1", "D#5:.5 G5:.5 A5:1 G5:.5 D#5:.5 C5:1", "D5:.5 F#5:.5 A5:1 F#5:.5 D5:.5 B4:1", "E5:1 G#5:1 B5:1 D6:1",
             "C6:1.5 A5:.5 E5:1 C5:1", "D5:.5 F#5:.5 A5:1 C6:.5 A5:.5 F#5:1", "G5:3 -:1", "-:4"]
    for volta in range(2):
        for c, nome in enumerate(acordes):
            onde = volta * 16 + c
            bossa(f, onde, nome, cavaquinho, 0.17, (0, 0.75, 1.5, 2.25, 2.75, 3.5))
            f.melodia(onde, canto[c], flauta if volta == 0 else piano, 0.34 if volta == 0 else 0.4)
            f.por(onde * 4 + 1, surdo(), 0.35)
            f.por(onde * 4 + 3, surdo(), 0.6)
            for i in range(16):
                f.por(onde * 4 + i / 4, chocalho(), 0.16 if i % 4 == 0 else 0.08)
            for q in (0, 0.75, 1.25, 2, 2.5, 3.25, 3.75):
                f.por(onde * 4 + q, tamborim(), 0.11)
            if volta == 1:
                for q, n in ((0, 880), (0.5, 880), (1, 1180), (2, 880), (2.75, 1180), (3.5, 1180)):
                    f.por(onde * 4 + q, agogo(n), 0.07)
    f.sala(0.12, 0.8)
    return f.fim()


def dia():
    """De dia: bossa tranquila."""
    f = Faixa(112, 32)
    acordes = "Cmaj7 Am7 Dm7 G7 Em7 A7 Dm7 G7 Fmaj7 Fm6 Em7 A7 Dm7 G7 C6 G7".split()
    canto = ["E5:1.5 G5:.5 B5:1 A5:1", "G5:1.5 E5:.5 C5:2", "F5:1.5 A5:.5 C6:1 A5:1", "B5:1.5 A5:.5 F5:2",
             "G5:1.5 B5:.5 D6:1 B5:1", "C#6:1.5 B5:.5 A5:1 G5:1", "F5:1 E5:.5 D5:1.5 F5:1", "G5:3 -:1",
             "A5:1.5 C6:.5 A5:1 G5:1", "G#5:1.5 C6:.5 G#5:1 F5:1", "G5:1.5 B5:.5 G5:1 E5:1", "G5:1 A5:.5 C#6:1.5 A5:1",
             "F5:1.5 E5:.5 D5:1 F5:1", "A5:1 G5:.5 F5:1.5 D5:1", "E5:3 -:1", "-:4"]
    for volta in range(2):
        for c, nome in enumerate(acordes):
            onde = volta * 16 + c
            bossa(f, onde, nome, violao, 0.24)
            f.melodia(onde, canto[c], flauta if volta == 0 else violao, 0.26 if volta == 0 else 0.6)
            for i in range(8):
                f.por(onde * 4 + i / 2, chocalho(), 0.12 if i % 2 else 0.07)
            for q in ((0, 1.5, 3) if onde % 2 == 0 else (1, 2.5)):
                f.por(onde * 4 + q, aro(), 0.13)
    f.sala(0.16)
    return f.fim()


def noite():
    """De noite: mais lenta e mais triste."""
    f = Faixa(84, 16)
    acordes = "Em7 Cmaj7 Am7 B7 Em7 Gmaj7 F#m7b5 B7 Cmaj7 D6 Bm7 Em7 Am7 B7 Em7 B7".split()
    canto = ["B4:1 D5:1 F#5:2", "E5:1.5 D5:.5 B4:2", "C5:1 E5:1 G5:1 E5:1", "D#5:3 -:1",
             "B4:1 D5:1 F#5:1 G5:1", "F#5:1.5 D5:.5 B4:2", "A4:1 C5:1 E5:1 C5:1", "B4:3 -:1",
             "G5:1.5 E5:.5 C5:2", "F#5:1.5 D5:.5 A4:2", "D5:1 F#5:1 A5:1 F#5:1", "G5:3 -:1",
             "E5:1 C5:1 A4:1 C5:1", "D#5:1.5 F#5:.5 A5:2", "G5:1 F#5:1 E5:2", "-:4"]
    for c, nome in enumerate(acordes):
        bossa(f, c, nome, violao, 0.22, (0, 1.5, 3))
        f.melodia(c, canto[c], piano, 0.42)
        for n in acorde(nome)[0][:3]:
            f.por(c * 4, cordas(n, 4 * f.batida), 0.05)
        for i in range(8):
            f.por(c * 4 + i / 2, chocalho(), 0.07 if i % 2 else 0.035)
        f.por(c * 4 + 2, aro(), 0.1)
    f.sala(0.26, 1.6)
    return f.fim()


def bunker():
    """No bunker: grave, abafada, com goteira."""
    f = Faixa(88, 16)
    linhas = [(("E2", 0), ("E2", 0.75), ("G2", 1.5), ("A2", 2.5), ("B2", 3.25)), (("E2", 0), ("E2", 0.75), ("D2", 1.5), ("E2", 2.5), ("F2", 3.25))]
    acordes = "Em Em F Em Em Em Am B7".split()
    for c in range(16):
        for nota, q in linhas[c % 2]:
            sobe = {"F": 1, "Am": 5, "B7": 7}.get(acordes[c // 2], 0)
            f.por(c * 4 + q, baixo(hz(nota) * 2 ** (sobe / 12), 0.6 * f.batida), 0.6)
        if c % 2 == 0:
            for n in acorde(acordes[c // 2])[0][:3]:
                f.por(c * 4, cordas(n, 8 * f.batida), 0.1)
        f.por(c * 4, surdo(), 0.5)
        f.por(c * 4 + 2.5, surdo(), 0.35)
        f.por(c * 4 + 1, aro(), 0.2)
        f.por(c * 4 + 3, aro(), 0.2)
        for i in range(8):
            f.por(c * 4 + i / 2 + (0.08 if i % 2 else 0), chocalho(), 0.09)
        if c % 4 in (1, 3):
            f.melodia(c, ["B4:.5 -:.5 G4:.5 -:.5 E4:1 -:1", "E5:.5 -:.5 D5:.5 B4:1.5 -:1"][c // 4 % 2], piano, 0.22)
        if c % 3 == 0:
            f.por(c * 4 + acaso.uniform(0, 3), bordas(varredura(900, 1700, 0.05) * np.linspace(1, 0, int(SR * 0.05))), 0.13)
    f.sala(0.35, 2.0)
    return f.fim()


def tensa():
    """Na batida da policia."""
    f = Faixa(150, 16)
    for c in range(16):
        sobe = [0, 0, 1, 0, 0, 0, 3, 1][c // 2]
        for i in range(8):
            f.por(c * 4 + i / 2, baixo(hz("D2") * 2 ** ((sobe + (12 if i in (3, 6) else 0)) / 12), 0.22 * f.batida), 0.6)
            f.por(c * 4 + i / 2, chocalho(), 0.2 if i % 2 else 0.1)
        for q in (0, 1.75, 2):
            f.por(c * 4 + q, surdo(), 0.55)
        for q in (1, 3, 3.75) if c % 4 == 3 else (1, 3):
            f.por(c * 4 + q, caixa_clara(), 0.3)
        if c % 2 == 0:
            for n in (hz("D4"), hz("F4"), hz("G#4")):
                f.por(c * 4, piano(n * 2 ** (sobe / 12), 0.3), 0.2)
                f.por(c * 4 + 1.5, piano(n * 2 ** (sobe / 12), 0.2), 0.16)
        for q in range(4):
            f.por(c * 4 + q, violao(hz("D5" if q % 2 == 0 else "Eb5") * 2 ** (sobe / 12), 0.2), 0.2)
    f.sala(0.12, 0.6)
    return f.fim()


# --- sons que se repetem. Tudo aqui precisa emendar o fim no comeco ---

def espalhar(dur, sons):
    x = np.zeros(int(SR * dur))
    for q, s, v in sons:
        x[(int(SR * q) + np.arange(len(s))) % len(x)] += s * v
    return x


def fogo():
    base = filtrar(ruido(SR * 4), 60, 500, True) * 0.35
    estalos = []
    for _ in range(70):
        t = tempo(acaso.uniform(0.004, 0.02))
        estalos.append((acaso.uniform(0, 4), bordas(filtrar(ruido(len(t)), 800, 7000) * np.exp(-t * 220), 0.0005, 0.001), acaso.uniform(0.2, 1.0) ** 2))
    return base * 0.5 + espalhar(4, estalos)


def motor(f, aspero):
    """Um segundo certo de voltas do motor, para emendar."""
    t = tempo(1.0)
    x = sum(seno(f * k, t, acaso.uniform(0, 6)) / k ** aspero for k in range(1, 14))
    pulso = 0.7 + 0.3 * np.sign(seno(f, t)) * np.abs(seno(f, t)) ** 0.5
    return filtrar(x * pulso, 30, 1600, True) + 0.12 * filtrar(ruido(SR), 200, 1500, True)


def lavadora():
    t = tempo(3.0)
    agua = filtrar(ruido(len(t)), 300, 2600, True) * (0.35 + 0.65 * np.abs(seno(1 / 3, t)) ** 2)
    ronco = seno(50, t) + 0.5 * seno(100, t) + 0.25 * seno(150, t)
    return agua * 0.8 + ronco * 0.16


def passaros():
    sons = []
    for _ in range(9):
        q, f = acaso.uniform(0, 14), acaso.uniform(2400, 4200)
        for i in range(int(acaso.integers(2, 6))):
            canto = varredura(f, f * acaso.uniform(1.1, 1.4), acaso.uniform(0.05, 0.1)) if i % 2 else varredura(f * 1.3, f, 0.08)
            sons.append((q + i * 0.13, bordas(canto, 0.01, 0.03), acaso.uniform(0.3, 1.0)))
    return espalhar(14, sons) + filtrar(ruido(SR * 14), 200, 900, True) * 0.05


def grilos():
    sons = []
    for f, passo, v in ((4300, 0.62, 1.0), (3900, 0.83, 0.5)):
        for q in np.arange(0, 9.9, 10 / round(10 / passo)):
            for i in range(4):
                t = tempo(0.022)
                sons.append((q + i * 0.034, bordas(seno(f, t), 0.006, 0.01), v))
    return espalhar(10, sons)


def chuva():
    chiado = filtrar(ruido(SR * 6), 900, 7000, True) * 0.5 + filtrar(ruido(SR * 6), 120, 600, True) * 0.3
    pingos = []
    for _ in range(160):
        f = acaso.uniform(700, 2600)
        t = tempo(acaso.uniform(0.01, 0.03))
        pingos.append((acaso.uniform(0, 6), bordas(seno(f, t) * np.exp(-t * 160), 0.001, 0.004), acaso.uniform(0.1, 0.5)))
    return chiado + espalhar(6, pingos)


# --- efeitos ---

def sino(f, dur, forca=5.0):
    t = tempo(dur)
    return bordas((seno(f, t) + 0.5 * seno(2.76 * f, t) * np.exp(-t * 5) + 0.25 * seno(5.4 * f, t) * np.exp(-t * 12)) * np.exp(-t * forca), 0.001)


def blip(f, dur, k=20):
    t = tempo(dur)
    return bordas((seno(f, t) + 0.3 * seno(2 * f, t) + 0.12 * seno(3 * f, t)) * np.exp(-t * k), 0.002)


def sopro(de, ate, dur, k=10):
    t = tempo(dur)
    return bordas(filtrar(ruido(len(t)), de, ate) * np.exp(-t * k), 0.004)


def golpe(f, dur=0.12, k=35):
    """Madeira ou chao."""
    t = tempo(dur)
    return bordas((np.sin(2 * np.pi * np.cumsum(f * (1 + np.exp(-t * 60))) / SR) + 0.4 * filtrar(ruido(len(t)), 200, 2500)) * np.exp(-t * k), 0.001)


def agua(dur, borbulhas):
    sons = [(0, bordas(filtrar(ruido(int(SR * dur)), 700, 5000), 0.05, 0.15), 0.35)]
    for _ in range(borbulhas):
        f = acaso.uniform(400, 1100)
        sons.append((acaso.uniform(0, dur - 0.08), bordas(varredura(f, f * 1.7, 0.05), 0.005, 0.02), acaso.uniform(0.2, 0.6)))
    return juntar(*sons)


def sirene():
    t = tempo(3.2)
    f = 760 + 260 * np.sin(2 * np.pi * 0.8 * t - 1.5)
    fase = 2 * np.pi * np.cumsum(f) / SR
    return bordas(filtrar(np.sin(fase) + 0.35 * np.sin(2 * fase) + 0.2 * np.sin(3 * fase), 300, 3500), 0.15, 0.9)


def partida():
    vezes = [(i * 0.13, sopro(80, 900, 0.09, 18), 0.8) for i in range(4)]
    t = tempo(0.8)
    f = 45 + 70 * np.exp(-((t - 0.25) / 0.2) ** 2)
    ronco = sum(np.sin(2 * np.pi * k * np.cumsum(f) / SR) / k for k in range(1, 9))
    return juntar(*vezes, (0.52, bordas(ronco, 0.03, 0.3), 0.7))


def notas(lista, passo, dur=0.3, k=9):
    return juntar(*[(i * passo, blip(hz(n), dur, k), 1.0) for i, n in enumerate(lista)])


def efeitos():
    moeda = juntar((0, sino(1976, 0.12, 14), 0.8), (0.07, sino(2637, 0.45, 8), 1.0))
    return {
        "passo": juntar((0, golpe(95, 0.08, 55), 1.0), (0, sopro(300, 1800, 0.05, 60), 0.3)),
        "porta_abre": juntar((0, golpe(300, 0.05, 60), 0.6), (0.04, bordas(filtrar(varredura(210, 330, 0.28) * (0.5 + 0.5 * np.sign(varredura(38, 60, 0.28))), 200, 2500), 0.03, 0.1), 0.3), (0.05, sopro(200, 1200, 0.25, 9), 0.3)),
        "porta_fecha": juntar((0, sopro(200, 1200, 0.1, 12), 0.2), (0.07, golpe(110, 0.2, 22), 1.0), (0.1, golpe(420, 0.05, 60), 0.5)),
        "abrir": juntar((0, blip(520, 0.08, 30), 0.7), (0.05, blip(780, 0.12, 24), 0.8)),
        "fechar": juntar((0, blip(780, 0.08, 30), 0.7), (0.05, blip(520, 0.12, 24), 0.8)),
        "tique": blip(1150, 0.04, 90),
        "clique": juntar((0, blip(880, 0.06, 45), 1.0), (0, sopro(2000, 8000, 0.02, 160), 0.4)),
        "errado": juntar((0, blip(233, 0.14, 12), 1.0), (0.12, blip(175, 0.24, 11), 1.0)),
        "certo": notas(["E5", "A5"], 0.09, 0.35, 10),
        "aviso": blip(660, 0.2, 16),
        "alerta": juntar(*[(i * 0.16, bordas(blip(f, 0.14, 5), 0.002, 0.02), 1.0) for i, f in enumerate((587, 494, 587, 494))]),
        "mensagem": juntar((0, blip(1047, 0.1, 22), 0.8), (0.09, blip(1397, 0.1, 22), 0.9), (0.18, blip(1760, 0.3, 14), 0.8)),
        "mensagem_sai": bordas(varredura(500, 1300, 0.11) * np.linspace(1, 0.2, int(SR * 0.11)), 0.01, 0.03),
        "dinheiro": moeda,
        "pagar": juntar((0, sopro(1500, 7000, 0.07, 30), 0.5), (0.05, sino(1319, 0.25, 14), 0.7), (0.02, golpe(260, 0.07, 45), 0.5)),
        "telefone": juntar(*[(k * 0.42 + i * 0.045, bordas(blip(1320 if i % 2 else 1100, 0.05, 10), 0.002, 0.01), 0.8) for k in range(2) for i in range(7)]),
        "campainha": juntar((0, sino(1568, 0.9, 4.5), 1.0), (0.14, sino(1568, 1.1, 4.0), 0.9)),
        "caixa": juntar((0, golpe(330, 0.06, 50), 0.6), (0.05, golpe(240, 0.08, 40), 0.7), (0.11, sino(2093, 0.8, 5), 1.0)),
        "forno_poe": juntar((0, sopro(300, 2200, 0.25, 12), 0.6), (0.18, golpe(130, 0.2, 22), 1.0)),
        "forno_pronto": juntar((0, sino(1319, 1.3, 3.2), 1.0), (0.02, sino(1323, 1.3, 3.2), 0.5)),
        "queimou": juntar((0, bordas(filtrar(ruido(int(SR * 0.9)), 2500, 9000), 0.02, 0.6), 0.5), (0, blip(220, 0.2, 10), 0.6), (0.18, blip(165, 0.4, 7), 0.6)),
        "geladeira": juntar((0, golpe(170, 0.1, 35), 0.8), (0.03, sopro(400, 3000, 0.2, 14), 0.4), (0.08, sino(2900, 0.2, 22), 0.12), (0.15, sino(3400, 0.2, 22), 0.1)),
        "comer": juntar(*[(i * 0.17, sopro(500, 4500, 0.09, 28), v) for i, v in enumerate((1.0, 0.8, 0.9))]),
        "beber": juntar((0, sopro(2500, 9000, 0.12, 25), 0.8), *[(0.22 + i * 0.16, bordas(varredura(260, 420, 0.08), 0.01, 0.03), 0.8) for i in range(3)]),
        "raspar": juntar(*[(i * 0.09, sopro(2500, 9000, 0.07, 18), 0.9) for i in range(5)]),
        "cadeado": juntar((0, sino(1900, 0.1, 40), 0.6), (0.09, golpe(500, 0.06, 50), 1.0), (0.1, sino(2500, 0.18, 25), 0.5)),
        "meta": notas(["C5", "E5", "G5", "C6", "G5", "C6"], 0.1, 0.45, 7),
        "sirene": sirene(),
        "pancada": juntar((0, sopro(300, 1800, 0.09, 22), 0.5), (0.07, golpe(150, 0.16, 24), 1.0), (0.08, golpe(320, 0.06, 45), 0.6)),
        "tiro": juntar((0, bordas(filtrar(ruido(int(SR * 0.5)), 80, 5000) * np.exp(-tempo(0.5) * 14), 0.001, 0.1), 1.0), (0, golpe(70, 0.3, 12), 0.9), (0.22, bordas(filtrar(ruido(int(SR * 0.7)), 80, 900) * np.exp(-tempo(0.7) * 6), 0.05, 0.2), 0.3)),
        "flagrante": juntar((0, golpe(70, 0.7, 6), 1.0), (0.02, sino(310, 1.2, 4), 0.5), *[(0.5 + i * 0.34, bordas(cordas(hz(n), 0.36 if i < 3 else 1.1), 0.02, 0.2), 0.6) for i, n in enumerate(("D4", "C#4", "C4", "B3"))]),
        "escada": juntar(*[(i * 0.14, sino(420 - i * 25, 0.14, 26), 0.7) for i in range(4)], *[(i * 0.14, golpe(160, 0.08, 40), 0.8) for i in range(4)]),
        "obra": juntar(*[(q, juntar((0, golpe(210, 0.12, 30), 1.0), (0, sino(1450, 0.12, 35), 0.35)), v) for q, v in ((0, 0.9), (0.2, 0.8), (0.4, 1.0), (0.68, 0.9), (0.84, 1.0))]),
        "sininho": juntar(*[(i * 0.07, sino(2350, 0.6, 7), 0.6 + 0.1 * i) for i in range(4)]),
        "partida": partida(),
        "roupa": juntar((0, sopro(700, 5000, 0.16, 10), 0.8), (0.12, sopro(500, 3500, 0.2, 11), 0.7)),
        "regar": agua(0.7, 10),
        "encher": agua(1.3, 26),
        "plantar": juntar(*[(i * 0.13, sopro(150, 1400, 0.12, 20), 0.9) for i in range(3)], (0.4, golpe(120, 0.12, 30), 0.7)),
        "colher": juntar(*[(q, sopro(1500, 7000, 0.12, 16), 0.8) for q in (0, 0.1, 0.24)], (0.26, blip(620, 0.12, 20), 0.5)),
        "embalar": juntar((0, bordas(filtrar(ruido(int(SR * 0.45)), 1200, 6000) * (0.6 + 0.4 * np.sign(seno(70, tempo(0.45)))), 0.02, 0.05), 0.7), (0.5, golpe(260, 0.08, 40), 0.9)),
        "voz": juntar((0, bordas(blip(300, 0.055, 14) + 0.5 * blip(620, 0.055, 18), 0.006, 0.015), 1.0)),
        "novo_jogo": juntar((0, notas(["G4", "B4", "D5", "G5"], 0.08, 0.6, 5), 1.0), (0.32, sino(1568, 1.0, 4), 0.25)),
    }


if __name__ == "__main__":
    audio, temporaria = Path(sys.argv[1]), Path(sys.argv[2])
    temporaria.mkdir(parents=True, exist_ok=True)
    todos = efeitos()
    for nome, x in todos.items():
        gravar(audio / f"{nome}.wav", x)
    repetidos = {"musica_tema": tema(), "musica_dia": dia(), "musica_noite": noite(), "musica_bunker": bunker(), "musica_tensa": tensa(),
                 "laco_fogo": fogo(), "laco_moto": motor(62, 0.7), "laco_carro": motor(41, 0.95), "laco_lavadora": lavadora(),
                 "laco_passaros": passaros(), "laco_grilos": grilos(), "laco_chuva": chuva()}
    for nome, x in repetidos.items():
        gravar(temporaria / f"{nome}.wav", x)
        # Uma emenda ruim aparece como um salto bem maior que os do resto
        saltos = np.abs(np.diff(x))
        print(f"{nome}: {len(x) / SR:.1f} s, volume {np.sqrt((x ** 2).mean()) / np.abs(x).max():.2f}, emenda {abs(x[0] - x[-1]) / np.percentile(saltos, 99.9):.2f}")
    print(len(todos), "efeitos")
