"""Lima menit berlalu, HP-nya mengintip dari tepi, lalu bertanya: masih bangun?"""
import math

import bahan as b
import panggung as p
import pemain
import ponsel
from gerak import goyah, halus, jepit, keluar, lewat, maju, pantul, rekam
from langit import langit_fajar
from naskah import saat

RENTANG = (1734, 1904)
POTONG = 60.7
POTONGAN = (POTONG,)
TAHAN, LEPAS = 62.05, 63.15


def _isi_layar(t):
    if t < TAHAN:
        return "cek_60"
    sisa = 60 - int(jepit((t - TAHAN) / (LEPAS - TAHAN) * 3.2, 0, 3))
    return f"tahan_{sisa}" if t < LEPAS else "cek_57"


def susun():
    layar = pemain.layar_berganti("cek", _isi_layar, RENTANG)
    pemain.nyala(layar, lambda t: 1.5, RENTANG)
    hp = ponsel.buat(layar)
    intip = saat("balik", "balik") - 0.1
    masuk = lambda t: pantul(maju(t, intip, intip + 1.1), 1.0, 5)
    rekam(hp, "location", lambda t: (3.9 - 2.35 * masuk(t), 0, 0.02 + goyah(t, 2, 0.01)) if t < POTONG else (0, 0, 0), RENTANG)
    rekam(hp, "rotation_euler", lambda t: (0, -0.5 + 0.28 * masuk(t), -0.3) if t < POTONG else (-0.35, 0, 0), RENTANG)
    _hitung_mundur()
    langit_fajar(lambda t: 0.12, RENTANG, jarak=70, besar=17, kuat=lambda t: 1.0)
    p.lantai(-1.0, (0.003, 0.005, 0.006), 0.12)
    p.lampu("kiri", (-3.4, -3.4, 2.4), (0.4, 4), 230, (0.8, 0.93, 1), (0, 0, 0))
    p.lampu("atas", (0, 0.4, 3.6), (4, 0.4), 160, (1, 0.93, 0.85), (0, 0, 0))
    x, y, z = ponsel.titik_layar(196, 797)
    tekan = lambda t: lewat(t, (61.3, -1.2), (TAHAN - 0.1, 0.3), (TAHAN, 1.0), (LEPAS, 1.0), (LEPAS + 0.25, -0.4))
    pemain.tetes(hp, lambda t: (x + 0.5 * (1 - halus(maju(t, 61.3, TAHAN - 0.08))), y, z), tekan, RENTANG)
    _cincin(hp, (x, y - 0.006, z))
    tanya, tombol = _miring(196, 392), _miring(196, 797)
    tatap = lambda t: lewat(t, (57.8, (0.1, 0, 0.25)), (59.3, (0.1, 0, 0.25)), (POTONG, (0.75, 0, 0.12))) if t < POTONG else lewat(t, (POTONG, tanya), (61.45, tanya), (TAHAN, tombol), (LEPAS, tombol), (63.5, _miring(196, 700)))
    dekat = lambda t: lewat(t, (POTONG, (-0.55, -1.25, 0.12)), (61.45, (-0.42, -1.12, 0.14)), (TAHAN, (0.34, -1.02, 0.30)), (LEPAS, (0.28, -0.92, 0.27)), (63.5, (0.3, -1.4, 0.4)))
    p.Kamera(
        RENTANG,
        lambda t: lewat(t, (57.8, (0.1, -7.1, 0.05)), (59.3, (0.0, -6.8, 0.05)), (POTONG, (0.75, -4.9, 0.0))) if t < POTONG else tuple(a + d for a, d in zip(tatap(t), dekat(t))),
        tatap, lambda t: 44 if t < POTONG else 56, lambda t: 0.9 if t < POTONG else 0.4,
    )


def _cincin(hp, pusat, jumlah=40, jari=0.082):
    """Titik-titik cahaya yang mengelilingi jari satu per satu selama tombolnya ditahan."""
    bara = b.menyala("cincin", b.JINGGA, 5)
    for i in range(jumlah):
        a = 2 * math.pi * i / jumlah
        titik = pemain.bola("titik", 0.0036, bara, (pusat[0] + jari * math.sin(a), pusat[1], pusat[2] + jari * math.cos(a)), hp, 12)
        nyala = TAHAN + (LEPAS - TAHAN - 0.05) * i / jumlah
        rekam(titik, "hide_render", lambda t: not nyala <= t < LEPAS + 0.12, RENTANG)


def _miring(x, y):
    lx, ly, lz = ponsel.titik_layar(x, y)
    return (lx, ly * math.cos(-0.35) - lz * math.sin(-0.35), ly * math.sin(-0.35) + lz * math.cos(-0.35))


def _hitung_mundur():
    """Jam kaca yang melompat dari 05:00 ke 00:00 dalam sekejap."""
    kaca = b.kaca(ior=1.5)
    sisa = lambda t: int(300 * (1 - halus(maju(t, 57.9, 59.3))))
    letak = {"menit": -1.35, "puluh": 0.75, "satu": 2.35}
    nilai = {"menit": lambda n: n // 60, "puluh": lambda n: n % 60 // 10, "satu": lambda n: n % 10}
    geser = lambda t: -0.9 * keluar(maju(t, 59.35, 60.0))
    for nama, x in letak.items():
        for satu in range({"menit": 6, "puluh": 6, "satu": 10}[nama]):
            benda = pemain.angka(str(satu), 2.1, 0.13, kaca)
            rekam(benda, "location", lambda t: (x - 0.4 + geser(t), 0.8, 0.35), RENTANG)
            rekam(benda, "hide_render", lambda t: t > POTONG or nilai[nama](sisa(t)) != satu, RENTANG)
    for tinggi in (0.0, 0.7):
        titik = pemain.bola("titik", 0.17, kaca)
        rekam(titik, "location", lambda t: (-0.7 + geser(t), 0.8, tinggi), RENTANG)
        rekam(titik, "hide_render", lambda t: t > POTONG, RENTANG)
