"""Matahari terbit di balik nama Gugah dari kaca, lalu HP-nya berputar maju."""
import math

import bahan as b
import panggung as p
import pemain
import ponsel
from gerak import goyah, keluar, lewat, maju, pantul, rekam
from langit import langit_fajar

RENTANG = (720, 839)


def susun():
    awal, muncul = 24.0, 25.55
    langit_fajar(lambda t: lewat(t, (awal, -0.055), (awal + 0.5, 0.0, keluar), (28, 0.035)), RENTANG, jarak=60, besar=13)
    kaca = b.kaca((1, 0.99, 0.97), 0.0, 1.5)
    induk = pemain.kosong("nama")
    pemain.tulisan("Gugah", 2.5, kaca, tebal=0.34, tumpul=0.075, induk=induk, rapat=1.0)
    rekam(induk, "rotation_euler", lambda t: (0, 0, 0.30 * (1 - keluar(maju(t, awal, awal + 1.5), 3)) - 0.05 * maju(t, awal, 28)), RENTANG)
    rekam(induk, "location", lambda t: lewat(t, (awal, (0, 0, 0.42)), (muncul, (0, 0, 0.42)), (muncul + 1.0, (0, 3.4, 0.75))), RENTANG)
    layar = b.layar("layar", "layar/goyang_0.jpg")
    pemain.nyala(layar, lambda t: 1.35, RENTANG)
    hp = ponsel.buat(layar)
    naik = lambda t: pantul(maju(t, muncul, muncul + 1.5), 0.9, 5)
    rekam(hp, "location", lambda t: (0, -1.2, -3.0 + 3.05 * naik(t) + goyah(t, 4, 0.012)), RENTANG)
    rekam(hp, "rotation_euler", lambda t: (0.05 * (1 - naik(t)), 0, math.pi * 1.15 * (1 - keluar(maju(t, muncul, muncul + 1.5), 3)) - 0.22 + 0.10 * maju(t, 27, 28)), RENTANG)
    pemain.debu(70, ((-5, 5), (-5, 3), (-0.9, 3.2)), RENTANG)
    p.lantai(-1.02, (0.002, 0.004, 0.005), 0.1)
    p.lampu("kunci kiri", (-4.5, -4.5, 3), (0.5, 5), 420, (0.8, 0.93, 1), (0, 0, 0.3))
    p.lampu("kunci kanan", (4.2, -3.4, 1.8), (0.35, 4.5), 260, (1, 0.9, 0.8), (0, 0, 0.3))
    p.lampu("atas", (0, 0.5, 4.5), (7, 0.4), 340, (1, 0.96, 0.9), (0, 0, 0))
    p.Kamera(
        RENTANG,
        lambda t: lewat(t, (awal, (-1.4, -6.2, 0.0)), (muncul, (0, -10.4, 0.2), lambda n: keluar(n, 3)), (muncul + 0.9, (0.15, -8.2, 0.15)), (28, (0.5, -4.9, 0.12))),
        lambda t: lewat(t, (awal, (0, 0, 0.4)), (muncul, (0, 0, 0.38)), (muncul + 0.9, (0, -0.4, 0.3)), (28, (0, -1.0, 0.1))),
        46, 1.1, lambda t: lewat(t, (muncul, (0, -0.2, 0.4)), (muncul + 0.8, (0, -1.25, 0.1))),
    )
