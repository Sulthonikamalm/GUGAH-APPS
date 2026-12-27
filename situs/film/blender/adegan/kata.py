"""Tiga janji, tiga pukulan: tanpa akun, tanpa internet, gratis."""

import bahan as b
import panggung as p
import pemain
from gerak import keluar, lewat, maju, rekam
from langit import langit_fajar
from naskah import mulai

RENTANG = (2100, 2204)
SELESAI = 73.5
POTONGAN = (mulai("internet"), mulai("gratis"))


def susun():
    akun, internet, gratis = mulai("akun"), mulai("internet"), mulai("gratis")
    putih = b.prinsip("putih", Base_Color=(0.86, 0.88, 0.88), Roughness=0.32, Coat_Weight=0.5)
    kaca = b.kaca(ior=1.5)
    for teks, awal, akhir, arah, bahan, besar in (
        ("Tanpa akun.", akun, internet, 1, putih, 1.2), ("Tanpa internet.", internet, gratis, -1, putih, 0.95), ("Gratis.", gratis, SELESAI, 0, kaca, 2.25),
    ):
        _pukul(teks, awal, akhir, arah, bahan, besar)
    langit_fajar(
        lambda t: 0.02 + 0.02 * maju(t, gratis, SELESAI), RENTANG, jarak=60, besar=14,
        kuat=lambda t: 1.0 if t >= gratis - 0.01 else 0.0, matahari=lambda t: 1.0 if t >= gratis - 0.01 else 0.0,
    )
    p.lantai(-1.25, kasar=0.08)
    sapu = p.lampu("sapuan", (0, -3, 2), (3.0, 5), 420, (0.95, 0.98, 1), (0, 0, 0))
    rekam(sapu, "location", lambda t: lewat(t, (akun, (-2.6, -4.5, 1.6)), (internet - 0.01, (3.4, -4.5, 1.6)), (internet, (2.6, -4.5, 1.6)), (gratis - 0.01, (-3.4, -4.5, 1.6)), (gratis, (-6, -5, 2.6)), (SELESAI, (2, -6, 2.6))), RENTANG)
    p.lampu("belakang", (0, 5, 4.5), (12, 0.5), 1500, (0.55, 0.85, 1), (0, 0, 0))
    p.lampu("hangat", (0, -1.5, -1.0), (9, 0.3), 110, b.JINGGA, (0, 0, 0.3))
    p.Kamera(
        RENTANG,
        lambda t: (0, -8.6, 0.0) if t < gratis else (0, lewat(t, (gratis, -5.4), (gratis + 0.45, -9.2, keluar), (SELESAI, -8.7)), -0.1),
        (0, 0, 0.05), 44, 1.0,
    )


def _pukul(teks, awal, akhir, arah, bahan, besar):
    """Tulisan datang cepat dengan putaran, mendarat di ketukan, lalu terus hanyut."""
    induk = pemain.kosong(teks)
    benda = pemain.tulisan(teks, besar, bahan, tebal=0.26 * besar / 1.4, tumpul=0.022 * besar, induk=induk)
    maju_masuk = lambda t: keluar(maju(t, awal - 0.02, awal + 0.32), 4)
    rekam(induk, "location", lambda t: (arah * (3.2 * (1 - maju_masuk(t)) + 0.12 - 0.24 * (t - awal)), -3.4 * (1 - maju_masuk(t)) * (arah != 0), 0.05), RENTANG)
    rekam(induk, "rotation_euler", lambda t: (0, 0, arah * (-0.75 * (1 - maju_masuk(t)) + 0.16 - 0.14 * (t - awal)) if arah else 0.12 - 0.12 * (t - awal)), RENTANG)
    rekam(benda, "hide_render", lambda t: not awal - 0.02 <= t < akhir - 0.01, RENTANG)
