"""Volumenya dikecilkan lewat tombol samping. Cairannya surut, lalu melonjak penuh lagi."""
import math

import bahan as b
import panggung as p
import pemain
import ponsel
from gerak import goyah, keluar, lewat, maju, pantul, rekam
from naskah import saat

RENTANG = (1905, 1979)
TINGGI = 1.5


def susun():
    naik = saat("volume", "naik") - 0.02
    tekanan = [63.75 + i * 0.2 for i in range(5)]
    turun = lambda t: sum(0.18 * keluar(maju(t, satu, satu + 0.16), 3) for satu in tekanan)
    isi = lambda t: max(0.05, 1 - turun(t)) if t < naik else lewat(t, (naik, 0.1), (66, 1.0, lambda n: pantul(min(1, n * 1.35), 1.6, 5)))
    layar = b.layar("layar", "layar/goyang_0.jpg")
    pemain.nyala(layar, lambda t: 0.35 + 1.35 * isi(t), RENTANG)
    hp = ponsel.buat(layar)
    lonjak = lambda t: math.exp(-max(0, t - naik) * 4) * (t > naik)
    hp.location.x = -0.62
    rekam(hp, "rotation_euler", lambda t: (0, 0.05 * lonjak(t) * math.sin(t * 60), -0.62 + 0.1 * maju(t, 63.5, 66)), RENTANG)
    tombol = ponsel.anak(hp, "volume")
    pencet = lambda t: max([0.0] + [math.sin(math.pi * maju(t, satu - 0.05, satu + 0.13)) for satu in tekanan])
    rekam(tombol, "location", lambda t: ponsel.BADAN[0] / 2 + 0.009 - 0.009 * pencet(t), RENTANG, 0)
    tetes = pemain.bola("tetes", 0.06, b.kaca(ior=1.38), induk=hp, halus=64)
    rekam(tetes, "location", lambda t: (ponsel.BADAN[0] / 2 + 0.05 + 0.035 * (1 - pencet(t)), 0, 0.35), RENTANG)
    rekam(tetes, "scale", lambda t: (0.8 - 0.25 * pencet(t), 1 + 0.12 * pencet(t), 1 + 0.12 * pencet(t)), RENTANG)
    rekam(tetes, "hide_render", lambda t: t > naik - 0.08, RENTANG)
    _tabung(isi, lonjak)
    p.lantai(-0.95, kasar=0.12)
    p.lampu("kiri", (-3.4, -2.4, 2.4), (0.4, 4), 260, (0.75, 0.92, 1), (0, 0, 0))
    p.lampu("belakang", (1.0, 2.6, 2.0), (3.4, 0.4), 360, (0.75, 0.92, 1), (0, 0, 0))
    p.lampu("kanan", (3.6, -1.4, 1.4), (0.3, 3.6), 170, b.FAJAR, (0, 0, 0))
    guncang = lambda t: 0.03 * lonjak(t)
    p.Kamera(
        RENTANG,
        lambda t: tuple(n + guncang(t) * math.sin(t * (71 + 13 * i)) + goyah(t, i, 0.006) for i, n in enumerate(lewat(t, (63.5, (1.05, -1.75, 0.55)), (64.0, (0.85, -1.9, 0.5)), (naik - 0.1, (0.6, -4.1, 0.2)), (66, (0.5, -4.5, 0.12))))),
        lambda t: lewat(t, (63.5, (-0.25, -0.2, 0.36)), (64.0, (-0.1, -0.1, 0.32)), (naik - 0.1, (0.12, 0, 0.0)), (66, (0.12, 0, 0))),
        50, lambda t: lewat(t, (63.5, 0.45), (naik, 0.9)),
    )


def _tabung(isi, lonjak):
    """Tabung kaca berisi cahaya cair setinggi volumenya."""
    x, dasar = 0.78, -TINGGI / 2
    ponsel.lempeng("tabung", (0.52, TINGGI, 0.26), 0.40, -0.2, b.kaca(ior=1.3), 0.06).location.x = x
    cair = b.menyala("cair", (1.0, 0.27, 0.05), 1)
    pemain.nyala(cair, lambda t: 0.9 + 0.7 * isi(t) + 2.2 * lonjak(t), RENTANG)
    isian = ponsel.lempeng("cair", (0.40, TINGGI - 0.12, 0.2), 0.28, -0.14, cair, 0.05)
    isian.location.x = x
    rekam(isian, "scale", lambda t: (1, 1, min(1.0, isi(t))), RENTANG)
    rekam(isian, "location", lambda t: dasar + 0.06 + (TINGGI - 0.12) / 2 * min(1.0, isi(t)), RENTANG, 2)
