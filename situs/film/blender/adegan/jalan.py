"""HP turun dari bantal, lalu berjalan tiga puluh langkah sementara matahari terbit di belakangnya."""
import math

import bpy

import bahan as b
import panggung as p
import pemain
import ponsel
from gerak import goyah, halus, keluar, lewat, maju, pantul, rekam
from langit import langit_fajar
from naskah import mulai, saat

RENTANG = (1470, 1733)
MULAI, SAMPAI = 50.95, 56.5
LANGKAH = 0.6
LANTAI = -ponsel.BADAN[1] / 2


def langkah(t):
    return 30 * maju(t, MULAI, SAMPAI) ** 1.3


def susun():
    turun = mulai("kasur") + 0.72
    layar = pemain.layar_berganti("jalan", lambda t: f"langkah_{int(langkah(t) + 0.02)}", RENTANG)
    pemain.nyala(layar, lambda t: 1.45, RENTANG)
    hp = ponsel.buat(layar)
    terbang = lambda t: maju(t, turun, turun + 0.42)
    ayun = lambda t: math.sin(math.pi * langkah(t)) * (MULAI < t < SAMPAI)

    def letak(t):
        x = halus(terbang(t))
        z = -0.10 * (1 - x) + 0.4 * math.sin(math.pi * terbang(t)) + 0.09 * abs(ayun(t))
        return (0.02 * ayun(t), 1.05 * (1 - x) - langkah(t) * LANGKAH, z - 0.04 * math.sin(math.pi * maju(t, turun + 0.42, turun + 0.62)))

    def putar(t):
        rebah = 1 - keluar(terbang(t), 2)
        bangkit = 0.18 * (1 - pantul(maju(t, turun + 0.4, turun + 1.3), 1.4, 5)) * (t > turun + 0.4)
        return (-1.32 * rebah + bangkit + 0.05 * abs(ayun(t)), 0.13 * ayun(t), 0.10 * ayun(t) + 0.25 * rebah)

    rekam(hp, "location", letak, RENTANG)
    rekam(hp, "rotation_euler", putar, RENTANG)
    _bantal()
    _jejak()
    naik = saat("matahari", "mataharinya")
    langit_fajar(
        lambda t: lewat(t, (49, -0.09), (MULAI, -0.075), (naik, 0.01, lambda n: n), (naik + 1.6, 0.115, lambda n: keluar(n, 3)), (57.8, 0.13)),
        RENTANG, jarak=70, besar=17, kuat=lambda t: lewat(t, (49, 0.5), (MULAI, 0.6), (naik + 1.0, 1.15)), matahari=lambda t: lewat(t, (MULAI, 0.55), (naik + 0.8, 1.0)),
    )
    p.lantai(LANTAI - 0.05, (0.003, 0.005, 0.006), 0.14)
    pemain.debu(150, ((-6, 6), (-26, 6), (-0.7, 3.5)), RENTANG)
    _lampu_ikut(letak)
    y = lambda t: letak(t)[1]
    samping = lambda t: lewat(t, (49, -1.9), (MULAI, -1.2), (naik, 1.5, lambda n: n), (57.8, 0.1))
    jarak = lambda t: lewat(t, (49, 4.0), (MULAI, 4.2), (naik, 4.4), (57.8, 6.4))
    p.Kamera(
        RENTANG,
        lambda t: (samping(t) + goyah(t, 8, 0.03), y(t) - jarak(t), lewat(t, (49, 1.0), (MULAI, 0.25), (naik, 0.0), (57.8, -0.25)) + goyah(t, 9, 0.02)),
        lambda t: (0, y(t), lewat(t, (49, -0.1), (MULAI, 0.05), (57.8, 0.3))),
        lambda t: lewat(t, (49, 48), (naik, 40), (57.8, 44)), 1.0, lambda t: (0, y(t) - 0.05, 0.1),
    )


def _lampu_ikut(letak):
    """Lampu studio yang berjalan bersama HP, supaya kacanya selalu berkilau."""
    pusat = pemain.kosong("rombongan")
    rekam(pusat, "location", lambda t: (0, letak(t)[1], 0), RENTANG)
    for isi in (("kiri", (-3.4, -2.6, 2.2), (0.4, 3.6), 170, (0.8, 0.93, 1)), ("kanan", (3.4, -2.2, 1.8), (0.4, 3.6), 150, b.FAJAR), ("atas", (0, 0.6, 3.6), (4, 0.3), 170, (1, 0.93, 0.85))):
        p.lampu(*isi).parent = pusat


def _bantal():
    """Bantal empuk: tengahnya menggembung, sisinya melesak, sudutnya meruncing."""
    butir, simpul, muka = 64, [], []
    for sisi in (1, -1):
        for i in range(butir + 1):
            for j in range(butir + 1):
                u, v = i / butir * 2 - 1, j / butir * 2 - 1
                gembung = ((1 - u**4) * (1 - v**4)) ** 0.42
                x = u * 1.42 * (1 - 0.09 * (1 - v * v))
                y = v * 0.92 * (1 - 0.12 * (1 - u * u))
                simpul.append((x, y, sisi * 0.27 * gembung))
        awal = 0 if sisi == 1 else (butir + 1) ** 2
        for i in range(butir):
            for j in range(butir):
                a = awal + i * (butir + 1) + j
                kotak = (a, a + butir + 1, a + butir + 2, a + 1)
                muka.append(kotak if sisi == 1 else kotak[::-1])
    jala = bpy.data.meshes.new("bantal")
    jala.from_pydata(simpul, [], muka)
    kain = b.prinsip("kain", Base_Color=(0.55, 0.6, 0.63), Roughness=0.9, Sheen_Weight=0.5)
    kerut, tonjol = b.simpul(kain, "ShaderNodeTexNoise"), b.simpul(kain, "ShaderNodeBump")
    kerut.inputs["Scale"].default_value, kerut.inputs["Distortion"].default_value = 2.4, 1.2
    tonjol.inputs["Strength"].default_value, tonjol.inputs["Distance"].default_value = 0.6, 0.12
    b.sambung(kain, kerut.outputs[0], tonjol.inputs["Height"])
    b.sambung(kain, tonjol.outputs[0], kain.node_tree.nodes["Principled BSDF"].inputs["Normal"])
    jala.materials.append(kain)
    for satu in jala.polygons:
        satu.use_smooth = True
    bantal = bpy.data.objects.new("bantal", jala)
    bantal.location, bantal.rotation_euler.z = (0, 1.35, LANTAI + 0.2), 0.12
    bpy.context.scene.collection.objects.link(bantal)


def _jejak():
    """Tiga puluh ubin yang menyala setiap kali dipijak."""
    for i in range(1, 31):
        bahan = b.menyala(f"ubin {i}", b.JINGGA, 0)
        inti = bahan.node_tree.nodes["Principled BSDF"]
        inti.inputs["Base Color"].default_value, inti.inputs["Coat Weight"].default_value = (0.01, 0.014, 0.016, 1), 1
        ubin = ponsel.lempeng("ubin", (1.5, 0.46, 0.09), 0.05, 0, bahan, 0.012)
        ubin.rotation_euler.x = math.pi / 2
        ubin.location = (0, -i * LANGKAH, LANTAI - 0.05)
        pijak = MULAI + (SAMPAI - MULAI) * (i / 30) ** (1 / 1.3)
        pemain.nyala(bahan, lambda t: (t >= pijak - 0.02) * (1.3 + 5 * math.exp(-max(0, t - pijak) * 5)), RENTANG)
