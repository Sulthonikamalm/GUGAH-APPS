"""Matahari penuh. HP melayang di depannya, lalu nama, janji, dan tombol unduh."""
import math

import bahan as b
import panggung as p
import pemain
import ponsel
from gerak import goyah, halus, keluar, lewat, maju, rekam
from langit import langit_fajar
from naskah import mulai

RENTANG = (2205, 2459)


def susun():
    awal, geser = 73.5, mulai("bangun") - 0.15
    layar = b.layar("layar", "layar/alarm.jpg")
    pemain.nyala(layar, lambda t: 1.45, RENTANG)
    hp = ponsel.buat(layar)
    naik = lambda t: keluar(maju(t, awal, awal + 1.7), 3)
    samping = lambda t: halus(maju(t, geser, geser + 1.3))
    rekam(hp, "location", lambda t: (1.42 * samping(t), 0, -2.3 * (1 - naik(t)) + 0.08 + goyah(t, 1, 0.02)), RENTANG)
    rekam(hp, "rotation_euler", lambda t: (0.02 + goyah(t, 2, 0.012), 0, 2.6 * (1 - naik(t)) - 0.36 * samping(t) + goyah(t, 3, 0.03)), RENTANG)
    langit_fajar(lambda t: lewat(t, (awal, 0.0), (82, 0.085, lambda n: keluar(n, 2))), RENTANG, jarak=60, besar=15, kuat=lambda t: lewat(t, (awal, 0.8), (geser, 1.0)), samping=lambda t: 0.235 * samping(t), lebar=0.62, matahari=lambda t: 1.0 - 0.35 * samping(t))
    p.lantai(-1.12, (0.003, 0.005, 0.006), 0.1)
    p.lampu("kiri", (-3.6, -3.4, 2.4), (0.5, 4), 330, (0.8, 0.94, 1), (0.6, 0, 0))
    p.lampu("kanan", (4.4, -2.6, 1.6), (0.4, 4), 240, b.FAJAR, (0.8, 0, 0))
    p.lampu("atas", (0.6, 0.6, 3.6), (4, 0.3), 230, (1, 0.95, 0.88), (0.6, 0, 0))
    pemain.debu(90, ((-4, 4), (-5, 3), (-1, 3)), RENTANG)
    _tulisan(geser)
    p.Kamera(
        RENTANG,
        lambda t: lewat(t, (awal, (0, -4.6, -0.25)), (geser, (0, -5.4, -0.05)), (geser + 1.5, (0.15, -6.5, 0.0)), (82, (0.1, -6.1, 0.0), lambda n: n)),
        lambda t: lewat(t, (awal, (0, 0, 0.12)), (geser, (0, 0, 0.08)), (geser + 1.5, (0.05, 0, 0.05)), (82, (0.05, 0, 0.05))),
        46, 1.3, lambda t: (1.42 * samping(t), -0.05, 0),
    )


def _tulisan(geser):
    putih = b.menyala("putih", (1.0, 0.985, 0.96), 1.5)
    gelap = b.prinsip("tinta", Base_Color=(0.02, 0.008, 0.003), Roughness=0.6)
    kiri = -2.02
    _muncul(pemain.tulisan("Gugah", 0.86, putih, "tebal", 0.03, 0.004, rata="LEFT"), (kiri, 0, 0.56), geser + 0.45)
    _muncul(pemain.tulisan("Besok pagi, beneran bangun.", 0.2, putih, "sedang", rata="LEFT", rapat=1.0), (kiri + 0.03, 0, -0.06), geser + 0.95)
    krem = b.menyala("krem", (1.0, 0.80, 0.62), 1.05)
    tombol = ponsel.lempeng("tombol", (2.0, 0.38, 0.19), 0.04, 0, krem, 0.012)
    _muncul(tombol, (kiri + 1.02, 0, -0.52), geser + 1.9, putar=False)
    _muncul(pemain.tulisan("Unduh gratis untuk Android", 0.135, gelap, "tebal", rapat=1.0), (kiri + 1.02, -0.004, -0.52), geser + 1.9)


def _muncul(benda, letak, pada, putar=True):
    """Naik dari kejauhan sambil menajam, seperti tulisan di iklan peluncuran."""
    x = lambda t: keluar(maju(t, pada, pada + 0.8), 4)
    rekam(benda, "location", lambda t: (letak[0], letak[1] - 1.3 * (1 - x(t)), letak[2] - 0.22 * (1 - x(t))), RENTANG)
    rekam(benda, "scale", lambda t: (max(1e-4, x(t) ** 0.4),) * 3, RENTANG)
    if putar:
        rekam(benda, "rotation_euler", lambda t: (math.pi / 2 - 0.5 * (1 - x(t)), 0, 0), RENTANG)
    rekam(benda, "hide_render", lambda t: t < pada, RENTANG)
