"""Gelap. Cahaya menelusuri siluet HP, layarnya menyala jam lima pagi, lalu alarmnya dimatikan."""
import math

import bahan as b
import panggung as p
import pemain
import ponsel
from gerak import goyah, halus, keluar, lewat, maju, rekam
from naskah import mulai, saat

RENTANG = (0, 209)
POTONG = 4.0
MEJA = -0.09
TEGAK = 0.72
POTONGAN = (POTONG,)


def susun():
    tekan = saat("matiin", "matiin") + 0.12
    menyala, padam = mulai("pagi") - 0.05, tekan + 0.14
    layar = pemain.layar_berganti("malam", lambda t: "biasa_tekan" if tekan < t else "biasa_0500", RENTANG)
    pemain.nyala(layar, lambda t: 1.5 * keluar(maju(t, menyala, menyala + 0.25)) * (1 - maju(t, padam, padam + 0.05)), RENTANG)
    hp = ponsel.buat(layar)
    dering = lambda t: maju(t, POTONG, POTONG + 0.1) * (1 - maju(t, tekan - 0.05, tekan)) * (math.sin(t * 5.2) > -0.35)
    rekam(hp, "location", lambda t: (0.006 * dering(t) * math.sin(t * 190), 0.004 * dering(t) * math.sin(t * 157), TEGAK * (t < POTONG)), RENTANG)
    # Di potongan pertama HP berdiri dan berputar pelan, setelah itu rebah di meja.
    putar = lambda t: (0, 0, lewat(t, (0, -0.86), (POTONG, -0.2))) if t < POTONG else (-math.pi / 2, 0, 0.012 * dering(t) * math.sin(t * 173))
    rekam(hp, "rotation_euler", putar, RENTANG)
    x, y, z = ponsel.titik_layar(290, 747)
    pemain.tetes(
        hp,
        lambda t: (x + 0.55 * (1 - halus(maju(t, tekan - 0.7, tekan - 0.1))), y, z - 0.35 * (1 - halus(maju(t, tekan - 0.7, tekan - 0.1)))),
        lambda t: lewat(t, (tekan - 0.7, -1.2), (tekan - 0.1, 0.35), (tekan, 1.0), (tekan + 0.16, 0.92), (tekan + 0.7, -1.4)),
        RENTANG,
    )
    p.lantai(MEJA, kasar=0.2)
    # Cahayanya datang dari atas belakang, jadi hanya tepi kaca yang berkilau dan layarnya tetap pekat.
    p.lampu("tepi", (-0.3, 0.75, 3.0), (3.0, 0.14), 240, (0.72, 0.88, 1), (0, 0.2, 0))
    p.lampu("tepi hangat", (2.6, 0.4, 1.7), (0.12, 2.4), 60, b.FAJAR)
    for x, awal, warna in ((-1.9, 0.35, (0.72, 0.88, 1)), (1.9, 0.95, (0.8, 0.93, 1))):
        siluet = p.lampu("siluet", (x, 1.5, TEGAK + 0.4), (0.22, 2.6), 0, warna, (0, 0, TEGAK))
        rekam(siluet.data, "energy", lambda t: 170 * halus(maju(t, awal, awal + 0.9)) * (t < POTONG), RENTANG)

    def letak_kamera(t):
        if t < POTONG:
            return lewat(t, (0, (0.25, -2.3, TEGAK - 0.1)), (POTONG, (0.0, -1.75, TEGAK + 0.24)))
        return tuple(
            n + goyah(t, i, 0.01)
            for i, n in enumerate(lewat(t, (POTONG, (1.45, -2.2, 1.5)), (tekan - 1.1, (0.78, -1.95, 1.6)), (tekan - 0.1, (0.42, -1.28, 0.62)), (tekan + 0.15, (0.42, -1.28, 0.62)), (6.99, (0.5, -1.6, 1.0))))
        )

    def tatap(t):
        if t < POTONG:
            return lewat(t, (0, (0, 0, TEGAK + 0.12)), (POTONG, (0, 0, TEGAK + 0.3)))
        return lewat(t, (tekan - 1.1, (0.02, -0.06, 0)), (tekan - 0.1, (0.15, -0.5, 0.04)), (tekan + 0.15, (0.15, -0.5, 0.04)), (6.99, (0.1, -0.3, 0)))

    lensa = lambda t: 60 if t < POTONG else 58
    p.Kamera(RENTANG, letak_kamera, tatap, lensa, lambda t: 0.5 if t < POTONG else 0.6)
