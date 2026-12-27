"""Studio putih. Jam, hari, dan nada dipilih dengan setetes kaca sebagai jarinya."""
import math

import bahan as b
import panggung as p
import pemain
import ponsel
from gerak import goyah, jepit, lewat
from naskah import mulai

RENTANG = (840, 989)
AWAL = 28.0


def susun():
    layar = pemain.layar_berganti("ubah", lambda t: f"ubah_{int(jepit(round((t - AWAL) * 30), 0, 164)):03d}", RENTANG)
    pemain.nyala(layar, lambda t: 1.5, RENTANG)
    hp = ponsel.buat(layar)
    hp.rotation_euler = (-0.92, 0, 0)
    p.studio_putih(-0.76, 4.5)
    p.langit((1.0, 0.97, 0.94), 0.5)
    p.lampu("jendela", (-3.6, 2.2, 4.6), (2.2, 2.2), 380, (1, 0.95, 0.88), (0, 0, 0))
    p.lampu("hangat", (3.6, 1.8, 1.6), (0.5, 3), 70, b.FAJAR, (0, 0, 0))
    _jari(hp)
    # Titik bidik di permukaan layar, dalam satuan layar aplikasi.
    roda, hari, nada, daftar = (_dunia(hp, *titik) for titik in ((196, 262), (165, 424), (205, 540), (196, 590)))
    potong_hari, potong_nada = mulai("hari") - 0.22, mulai("nada") - 0.25
    tatap = lambda t: lewat(
        t, (AWAL, _dunia(hp, 196, 380)), (AWAL + 0.55, roda), (potong_hari - 0.1, roda), (potong_hari + 0.35, hari),
        (potong_nada - 0.05, hari), (potong_nada + 0.35, nada), (potong_nada + 0.6, nada), (potong_nada + 1.2, daftar),
    )
    geser = lambda t: lewat(
        t, (AWAL, (-1.9, -3.4, 2.3)), (AWAL + 0.55, (-0.42, -1.12, 0.86)), (potong_hari - 0.1, (-0.25, -1.08, 0.80)),
        (potong_hari + 0.35, (0.55, -0.98, 0.62)), (potong_nada - 0.05, (0.42, -0.95, 0.64)),
        (potong_nada + 0.35, (-0.42, -1.05, 0.9)), (potong_nada + 0.6, (-0.4, -1.05, 0.9)), (potong_nada + 1.2, (-0.6, -1.75, 1.55)), (33, (-0.5, -1.6, 1.45)),
    )
    p.Kamera(
        RENTANG,
        lambda t: tuple(a + g + goyah(t, i, 0.008) for i, (a, g) in enumerate(zip(tatap(t), geser(t)))),
        tatap, 50, 0.42,
    )


def _dunia(hp, x, y):
    lx, ly, lz = ponsel.titik_layar(x, y)
    c, s = math.cos(hp.rotation_euler.x), math.sin(hp.rotation_euler.x)
    return (lx, ly * c - lz * s, ly * s + lz * c)


def _jari(hp):
    hari, nada = AWAL + 1.9, AWAL + 3.2
    # Tetesnya menyeret roda jam, menyapu hari, membuka daftar nada, lalu memilih Genderang.
    letak = lambda t: ponsel.titik_layar(*lewat(
        t, (AWAL + 0.05, (60, 330)), (AWAL + 0.3, (119, 232)), (AWAL + 0.68, (119, 300)), (AWAL + 0.72, (270, 226)),
        (AWAL + 1.4, (270, 312)), (hari - 0.02, (40, 418)), (hari + 0.54, (264, 418), lambda n: n), (nada - 0.05, (240, 542)),
        (nada + 0.2, (240, 542)), (nada + 0.7, (150, 516)), (nada + 1.0, (150, 516)), (33, (260, 640)),
    ))
    tekan = lambda t: lewat(
        t, (AWAL, -0.5), (AWAL + 0.3, 0.8), (AWAL + 0.66, 0.8), (AWAL + 0.72, 0.8), (AWAL + 1.38, 0.8), (AWAL + 1.6, 0.35),
        (hari - 0.02, 0.8), (hari + 0.56, 0.8), (hari + 0.8, 0.2), (nada - 0.02, 0.95), (nada + 0.18, 0.4),
        (nada + 0.68, 0.45), (nada + 0.76, 0.95), (nada + 0.95, 0.4), (nada + 1.4, -0.8),
    )
    pemain.tetes(hp, letak, tekan, RENTANG, 0.046)
