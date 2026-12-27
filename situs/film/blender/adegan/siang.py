"""Tahu-tahu siang. Jam raksasa berlari dari 05:00 ke 08:52 sementara bayangannya menyapu lantai."""
import math

import bahan as b
import panggung as p
import pemain
from gerak import goyah, halus, keluar, lewat, maju, rekam

RENTANG = (300, 389)
AWAL, TIBA = 10.0, 11.45
TINGGI = 3.0
# Letak tengah setiap angka terhadap titik dua, dalam satuan kisi angka.
SELOT = ((-127, lambda m: m // 600), (-50, lambda m: m // 60 % 10), (50, lambda m: m % 60 // 10), (127, lambda m: m % 10))


def menit(t):
    return int(300 + 232 * halus(maju(t, AWAL - 0.25, TIBA)))


def susun():
    gelap = b.prinsip("angka gelap", Base_Color=(0.003, 0.014, 0.017), Roughness=0.25, Specular_IOR_Level=0.35)
    tengah = TINGGI / 2 + 0.2
    for x, ambil in SELOT:
        for satu in sorted({ambil(m) for m in range(300, 533)}):
            benda = pemain.angka(str(satu), TINGGI, 0.135, gelap, (x * TINGGI / 100, 0, tengah))
            rekam(benda, "hide_render", lambda t: ambil(menit(t)) != satu, RENTANG)
    for z in (-0.2, 0.2):
        pemain.bola("titik", 0.25, gelap, (0, 0, tengah + z * TINGGI))
    p.studio_putih(0, 16)
    p.langit((1.0, 0.985, 0.96), 0.5)
    # Matahari berlari di belakang angka, seperti jam matahari yang dipercepat.
    putar = lambda t: lewat(t, (AWAL, -1.15), (TIBA, 0.42), (13.0, 0.62, lambda n: n))
    matahari = p.lampu("matahari", (0, 9, 6), (0.45, 0.45), 9000, (1, 0.9, 0.76), (0, 0, 1))
    rekam(matahari, "location", lambda t: (11 * math.sin(putar(t)), 10 * math.cos(putar(t)), 6.5), RENTANG)
    p.lampu("isi", (4, -9, 7), (6, 6), 260, (0.92, 0.97, 1), (0, 0, 1))
    x = lambda t: keluar(maju(t, AWAL, AWAL + 0.9), 4)
    hantam = lambda t: keluar(maju(t, TIBA - 0.06, TIBA + 0.35), 4)
    p.Kamera(
        RENTANG,
        lambda t: (-3.2 * (1 - x(t)) - 1.6 + 2.2 * maju(t, AWAL, 13), -3.4 - 9.3 * x(t) + 1.7 * hantam(t) + 0.5 * maju(t, TIBA, 13), 2.5 + 0.7 * x(t) + goyah(t, 2, 0.04)),
        lambda t: (0.0, 0, 1.6 - 0.45 * x(t)),
        lambda t: 28 + 8 * x(t), 1.2, (0, -0.2, 1.5),
        lambda t: 0.12 * (1 - x(t)) - 0.03 * hantam(t),
    )
