"""Bingkai yang sama persis dengan pembuka. Kali ini yang menyala adalah Gugah."""
import math

import bahan as b
import panggung as p
import pemain
import ponsel
from gerak import halus, keluar, lewat, maju, rekam
from naskah import mulai

RENTANG = (1170, 1238)


def susun():
    hidup, dering = mulai("pagi2") + 0.02, 40.5
    layar = b.layar("layar", "layar/goyang_0.jpg")
    pemain.nyala(layar, lambda t: lewat(t, (hidup, 0.0), (hidup + 0.3, 2.3, keluar), (hidup + 1.0, 1.6)), RENTANG)
    hp = ponsel.buat(layar)
    getar = lambda t: 0.007 * maju(t, dering, dering + 0.15)
    rekam(hp, "location", lambda t: (getar(t) * math.sin(t * 190), 0, getar(t) * math.sin(t * 157)), RENTANG)
    rekam(hp, "rotation_euler", lambda t: (0, getar(t) * 1.6 * math.sin(t * 171), lewat(t, (39, -0.5), (41.3, 0.04))), RENTANG)
    p.lantai(-0.81, kasar=0.16)
    for x, warna in ((-1.9, (0.72, 0.88, 1)), (1.9, (0.8, 0.93, 1))):
        siluet = p.lampu("siluet", (x, 1.5, 0.4), (0.22, 2.6), 0, warna, (0, 0, 0))
        rekam(siluet.data, "energy", lambda t: 170 * halus(maju(t, 38.9, 39.4)), RENTANG)
    # Fajar menyala dari balik HP begitu layarnya hidup.
    fajar = p.lampu("fajar", (0, 0.9, 0.0), (1.4, 2.0), 0, b.JINGGA, (0, 9, 0.3), memantul=False, bentuk="ELLIPSE")
    rekam(fajar.data, "energy", lambda t: lewat(t, (hidup, 0), (hidup + 0.4, 230, keluar), (41.3, 380)), RENTANG)
    p.bidang("dinding", (30, 12), (0, 5, 3), b.prinsip("dinding", Base_Color=(0.05, 0.05, 0.05), Roughness=0.9), (math.pi / 2, 0, 0))
    p.Kamera(
        RENTANG,
        lambda t: lewat(t, (39, (0.12, -2.1, 0.0)), (dering, (0.02, -1.85, 0.2)), (41.3, (0.0, -2.9, 0.1))),
        lambda t: lewat(t, (39, (0, 0, 0.2)), (dering, (0, 0, 0.26)), (41.3, (0, 0, 0.06))), 58, 0.6,
    )
