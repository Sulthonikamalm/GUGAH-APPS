"""Tombol daya ditekan. Gelap total. Lalu HP menyala lagi, dan alarmnya lanjut."""
import math

import bpy

import bahan as b
import panggung as p
import pemain
import ponsel
from gerak import goyah, jepit, keluar, lewat, maju, rekam
from naskah import saat

RENTANG = (1980, 2099)


def susun():
    tekan = saat("mati", "dimatiin") + 0.05
    hidup, ledak = saat("mati", "nyala"), saat("mati", "lanjut")
    layar = b.layar("layar", "layar/goyang_0.jpg")
    terang = lambda t: lewat(
        t, (tekan + 0.06, 1.5), (tekan + 0.14, 0.0), (hidup, 0.0), (hidup + 0.35, 0.10), (ledak - 0.02, 0.16), (ledak + 0.12, 2.6, keluar), (70, 1.6),
    )
    pemain.nyala(layar, terang, RENTANG)
    hp = ponsel.buat(layar)
    sentak = lambda t: math.exp(-max(0, t - ledak) * 3) * (t > ledak)
    dering = lambda t: 0.007 * (t > ledak) + 0.007 * (t < tekan)
    rekam(hp, "location", lambda t: (dering(t) * math.sin(t * 185), 0, 0.02 + 0.22 * sentak(t) * math.sin(jepit((t - ledak) * 6, 0, math.pi))), RENTANG)
    rekam(hp, "rotation_euler", lambda t: (0.12 * sentak(t), dering(t) * 2 * math.sin(t * 171), lewat(t, (66, -0.72), (tekan, -0.66), (hidup, -0.1), (70, 0.12))), RENTANG)
    pencet = lambda t: math.sin(math.pi * maju(t, tekan - 0.1, tekan + 0.3))
    rekam(ponsel.anak(hp, "daya"), "location", lambda t: ponsel.BADAN[0] / 2 + 0.009 - 0.009 * pencet(t), RENTANG, 0)
    tetes = pemain.bola("tetes", 0.06, b.kaca(ior=1.38), induk=hp, halus=64)
    datang = lambda t: maju(t, tekan - 0.45, tekan - 0.05) - maju(t, tekan + 0.25, tekan + 0.5)
    rekam(tetes, "location", lambda t: (ponsel.BADAN[0] / 2 + 0.046 + 0.7 * (1 - datang(t)) ** 2, 0, 0.16), RENTANG)
    rekam(tetes, "hide_render", lambda t: datang(t) <= 0, RENTANG)
    _cincin(ledak)
    _percikan(ledak)
    p.lantai(-0.86, kasar=0.13)
    studio = lambda t: lewat(t, (tekan + 0.05, 1.0), (tekan + 0.3, 0.45), (ledak, 0.45), (ledak + 0.2, 1.0))
    for nama, letak, ukuran, kuat, warna in (
        ("kiri", (-3.2, -2.2, 2.4), (0.4, 4), 230, (0.75, 0.92, 1)), ("kanan", (3.0, -0.6, 1.8), (0.4, 3.4), 520, (0.8, 0.94, 1)), ("atas", (0, 1.2, 3.4), (3.6, 0.3), 260, (0.75, 0.92, 1)),
    ):
        lampu = p.lampu(nama, letak, ukuran, kuat, warna)
        rekam(lampu.data, "energy", lambda t: kuat * studio(t), RENTANG)
    fajar = p.lampu("fajar", (0, 1.1, 0.1), (1.6, 2.2), 0, b.JINGGA, (0, 8, -0.4))
    rekam(fajar.data, "energy", lambda t: lewat(t, (ledak, 0), (ledak + 0.15, 1500, keluar), (70, 600)), RENTANG)
    p.Kamera(
        RENTANG,
        lambda t: tuple(n + 0.05 * sentak(t) * math.sin(t * (67 + 17 * i)) + goyah(t, i, 0.006) for i, n in enumerate(lewat(t, (66, (1.0, -1.7, 0.42)), (tekan - 0.1, (0.86, -1.2, 0.3)), (tekan + 0.2, (0.86, -1.2, 0.3)), (hidup + 0.1, (0.0, -2.7, 0.12)), (ledak, (0, -2.5, 0.1)), (ledak + 0.3, (0.1, -5.2, 0.15), keluar), (70, (0.2, -5.7, 0.2))))),
        lambda t: lewat(t, (66, (0.05, 0, 0.12)), (tekan + 0.2, (0.18, -0.1, 0.16)), (hidup + 0.1, (0, 0, 0.05)), (70, (0, 0, 0.05))),
        50, lambda t: lewat(t, (66, 0.45), (tekan + 0.2, 0.45), (hidup, 0.7), (ledak + 0.3, 1.0)),
    )


def _cincin(ledak):
    """Gelombang kejut bercahaya di lantai."""
    bahan = b.menyala("cincin", b.JINGGA, 0)
    pemain.nyala(bahan, lambda t: 16 * (t > ledak) * math.exp(-max(0, t - ledak) * 3.2), RENTANG)
    for tunda in (0.0, 0.12, 0.26):
        bpy.ops.mesh.primitive_torus_add(major_radius=1, minor_radius=0.006, major_segments=160, location=(0, 0, -0.85))
        benda = bpy.context.object
        benda.data.materials.append(bahan)
        jari = lambda t: 0.01 + 7.5 * keluar(maju(t, ledak + tunda, ledak + tunda + 1.5), 2)
        rekam(benda, "scale", lambda t: (jari(t), jari(t), 1), RENTANG)


def _percikan(ledak):
    bara = b.menyala("bara", (1.0, 0.45, 0.14), 14)

    def lempar(acak):
        arah, cepat, naik = acak.uniform(0, 2 * math.pi), acak.uniform(1.2, 6.5), acak.uniform(-0.4, 3.4)
        umur, z = acak.uniform(0.6, 1.4), acak.uniform(-0.7, 0.7)

        def lintasan(t):
            u = jepit(t - ledak, 0, umur)
            rem = (1 - math.exp(-2.4 * u)) / 2.4
            letak = (cepat * math.cos(arah) * rem, 0.5 * cepat * math.sin(arah) * rem + 0.1, max(-0.85, z + naik * rem - 1.4 * u * u))
            return letak, (0 < u < umur) * (1 - u / umur) ** 0.6

        return lintasan

    pemain.percikan(190, bara, lempar, RENTANG)
