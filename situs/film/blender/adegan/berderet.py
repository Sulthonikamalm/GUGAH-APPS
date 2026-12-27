"""Alarm berikutnya, dan berikutnya lagi. Semuanya dimatikan, satu per satu."""
import math

import bahan as b
import panggung as p
import pemain
import ponsel
from gerak import keluar, lewat, maju, rekam
from naskah import mulai, saat

RENTANG = (210, 299)
JAM = ("0500", "0510", "0520", "0530", "0540", "0550", "0600")


def susun():
    awal, padam = mulai("lagi"), saat("lagi", "matiin")
    for i, jam in enumerate(JAM):
        layar = b.layar(f"layar {jam}", f"layar/biasa_{jam}.jpg")
        hidup, mati = awal - 0.1 + i * 0.125, padam + 0.12 + i * 0.105
        pemain.nyala(layar, lambda t, h=hidup, m=mati: 1.7 * keluar(maju(t, h, h + 0.12)) * (1 - maju(t, m, m + 0.05)), RENTANG)
        hp = ponsel.buat(layar)
        hp.location = (i * 1.22, i * 0.92, 0)
        # Setiap HP tersentak sedikit saat dimatikan, seperti ditepuk.
        rekam(hp, "rotation_euler", lambda t, m=mati: (-0.16 * math.sin(math.pi * maju(t, m - 0.03, m + 0.3)), 0, -0.52), RENTANG)
    p.lantai(-ponsel.BADAN[1] / 2, kasar=0.13)
    p.lampu("tepi", (-3.0, 5, 2.2), (0.3, 7), 700, (0.72, 0.88, 1), (2.5, 2, 0))
    p.lampu("tepi kanan", (7.5, -1.5, 2.4), (0.3, 6), 520, (0.85, 0.94, 1), (3, 2, 0))
    p.lampu("atas", (3.0, 4.4, 4.2), (9, 0.4), 620, (0.85, 0.94, 1), (3, 2, 0))
    x = lambda t: maju(t, 7.0, 10.0)
    p.Kamera(
        RENTANG,
        lambda t: (-1.2 + 2.5 * x(t), -2.9 + 0.9 * x(t), 0.05 + 0.3 * x(t)),
        lambda t: (0.75 + 3.1 * x(t), 0.6 + 1.9 * x(t), -0.04),
        38, 0.6,
        lambda t: lewat(t, (awal, (0, 0, 0)), (awal + 0.9, (3.6, 2.7, 0)), (padam, (1.8, 1.4, 0)), (padam + 0.9, (6.0, 4.6, 0))),
    )
