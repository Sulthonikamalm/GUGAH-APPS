"""Dua puluh goyangan, lalu HP-nya menggeleng: belum selesai."""
import math

import bahan as b
import panggung as p
import pemain
import ponsel
from gerak import goyah, halus, jepit, keluar, lewat, maju, pantul, rekam
from langit import langit_fajar
from naskah import mulai, saat

RENTANG = (1239, 1469)
MULAI, HENTI = 42.5, 46.0


def hitungan(t):
    return int(jepit(math.floor((t - MULAI) / (HENTI - MULAI) * 20 + 0.001), 0, 20))


def susun():
    ganti = mulai("belum") - 0.1
    layar = pemain.layar_berganti("goyang", lambda t: "langkah_0" if t > ganti else f"goyang_{hitungan(t)}", RENTANG)
    pemain.nyala(layar, lambda t: 1.5, RENTANG)
    hp = ponsel.buat(layar)
    kuat = lambda t: lewat(t, (MULAI - 0.05, 0), (MULAI + 0.2, 1), (HENTI - 0.12, 1.25), (HENTI + 0.12, 0))
    fase = lambda t: (t - MULAI) / (HENTI - MULAI) * 20 * math.pi
    eits, geleng = mulai("belum"), saat("belum", "belum")
    # Menggeleng jenaka: miring ke kiri, lalu ke kanan, lalu tegak lagi.
    miring = lambda t: 0.24 * pantul(maju(t, eits, eits + 0.9), 1.2, 6) * (1 - halus(maju(t, geleng - 0.05, geleng + 0.12))) - 0.22 * pantul(
        maju(t, geleng, geleng + 0.9), 1.2, 6
    ) * (1 - halus(maju(t, 47.9, 48.3)))
    lompat = lambda t: 0.12 * math.sin(math.pi * maju(t, eits, eits + 0.24)) + 0.12 * math.sin(math.pi * maju(t, geleng, geleng + 0.24))
    rekam(hp, "location", lambda t: (0.34 * kuat(t) * math.sin(fase(t)), 0, 0.05 + lompat(t) + 0.06 * kuat(t) * math.sin(fase(t) * 2)), RENTANG)
    rekam(
        hp, "rotation_euler",
        lambda t: (0.03, 0.42 * kuat(t) * math.sin(fase(t) + 0.5) + miring(t), 0.2 * kuat(t) * math.sin(fase(t) * 0.5) + lewat(t, (41.3, -0.3), (42.4, 0.0))),
        RENTANG,
    )
    _angka_apit(lambda t: 0 if t > ganti else hitungan(t))
    _percikan(hp)
    langit_fajar(lambda t: -0.10, RENTANG, kuat=lambda t: 0.75, matahari=lambda t: 0)
    p.lantai(-1.0, kasar=0.1)
    p.lampu("kiri", (-4, -3, 2.6), (0.4, 4), 230, (0.8, 0.93, 1), (0, 0, 0))
    p.lampu("kanan", (4, -2.4, 2), (0.4, 4), 190, b.FAJAR, (0, 0, 0))
    p.lampu("atas", (0, 1.0, 4), (5, 0.4), 260, (0.85, 0.95, 1), (0, 0, 0))
    putar = lambda t: lewat(t, (41.3, -0.35), (42.4, -0.1), (HENTI, 0.32, lambda n: n), (46.8, 0.0), (49, -0.08))
    jauh = lambda t: lewat(t, (41.3, 4.2), (42.3, 3.5), (42.9, 7.4, keluar), (HENTI, 6.3, lambda n: n), (46.7, 4.6), (49, 4.1))
    p.Kamera(
        RENTANG,
        lambda t: (jauh(t) * math.sin(putar(t)) + 0.02 * kuat(t) * math.sin(t * 61), -jauh(t) * math.cos(putar(t)), 0.12 + goyah(t, 6, 0.02) + 0.02 * kuat(t) * math.sin(t * 53)),
        lambda t: (0, 0, lewat(t, (41.3, 0.15), (42.9, 0.12), (46.8, 0.1))), 46, 0.9, (0, -0.05, 0.1),
    )


def _angka_apit(nilai):
    """Angka neon raksasa yang mengapit HP: puluhan di kiri, satuan di kanan."""
    pijar = b.menyala("neon", (1.0, 0.40, 0.12), 2.6)
    # Neonnya baru hidup saat dihitung, dan berkedip sebelum hitungan berikutnya.
    ulang = saat("belum", "belum")
    gelap = lambda t: t < MULAI - 0.04 or mulai("belum") - 0.1 < t < ulang or ulang + 0.07 < t < ulang + 0.14
    for x, ambil, pilihan in ((-1.75, lambda n: n // 10, range(3)), (1.75, lambda n: n % 10, range(10))):
        for satu in pilihan:
            benda = pemain.angka(str(satu), 2.5, 0.062, pijar, (x, 1.5, 0.35))
            rekam(benda, "hide_render", lambda t: gelap(t) or ambil(nilai(t)) != satu, RENTANG)


def _percikan(hp):
    bara = b.menyala("bara", (1.0, 0.45, 0.14), 14)

    def lempar(acak):
        lahir = MULAI + acak.random() * (HENTI - MULAI)
        sisi = acak.choice((-1, 1))
        awal = (sisi * 0.45, acak.uniform(-0.1, 0.1), acak.uniform(-0.6, 0.8))
        cepat = (sisi * acak.uniform(1.0, 4.2), acak.uniform(-1.8, 1.2), acak.uniform(-0.2, 3.0))
        umur = acak.uniform(0.5, 1.3)

        def lintasan(t):
            u = jepit(t - lahir, 0, umur)
            rem = (1 - math.exp(-2.2 * u)) / 2.2
            letak = (awal[0] + cepat[0] * rem, awal[1] + cepat[1] * rem, max(-0.99, awal[2] + cepat[2] * rem - 1.5 * u * u))
            return letak, (0 < u < umur) * (1 - u / umur) ** 0.6

        return lintasan

    pemain.percikan(170, bara, lempar, RENTANG)
