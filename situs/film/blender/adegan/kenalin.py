"""Dua kilasan dekat: punggung HP dengan logonya, lalu lensa kameranya."""
import math

import bahan as b
import panggung as p
import ponsel
from gerak import lewat, rekam

RENTANG = (690, 719)
POTONG = 23.5
POTONGAN = (POTONG,)


def susun():
    hp = ponsel.buat(b.layar("layar", "layar/goyang_0.jpg"))
    punggung = lambda t: t < POTONG
    rekam(hp, "rotation_euler", lambda t: (0, 0, math.pi - 0.5 + 0.22 * (t - 23)) if punggung(t) else (0.0, 0.0, math.pi + 0.55 - 0.3 * (t - 23.5)), RENTANG)
    p.lantai(-0.86, kasar=0.12)
    kunci = p.lampu("kunci", (0, -2, 1), (0.7, 3.4), 130, (1, 0.94, 0.87), (0, 0, 0))
    rekam(kunci, "location", lambda t: lewat(t, (23, (-3.4, -1.8, 0.9)), (23.49, (0.4, -3.4, 0.7)), (23.5, (0.4, -3.6, 1.2)), (24, (3.0, -2.6, 0.9))), RENTANG)
    p.lampu("tepi", (2.0, 1.7, 1.2), (0.3, 3.4), 260, b.FAJAR)
    p.lampu("tepi dingin", (-2.2, 1.4, 1.4), (0.3, 3.4), 200, (0.7, 0.9, 1))
    p.lampu("atas", (0, 0.2, 3), (3.4, 0.4), 150)
    p.Kamera(
        RENTANG,
        lambda t: (0.5 - 0.5 * (t - 23), -2.5 + 0.3 * (t - 23), 0.3) if punggung(t) else (-0.25 + 0.3 * (t - 23.5), -1.25, 0.72),
        lambda t: (0.03, 0, 0.22) if punggung(t) else (0.17, -0.05, 0.56),
        lambda t: 66 if punggung(t) else 70, 0.5,
    )
